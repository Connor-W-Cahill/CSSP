class GroupsController < ApplicationController
  before_action :set_account, only: [:show, :edit, :update, :destroy]
  
  skip_before_action :authenticate_user!, only: [:create], raise: false
        before_action do
        redirect_to new_user_session_path unless current_user && !User2Group.where(user_id: current_user.id, group_id: 1).first.nil?
  end

  respond_to :html

  def index
    @groups = Group.all
    @assoc2groups = User2Group.all
    #respond_with(@groups)
    fresh_when(@groups)
  end

  def create
    group = params[:new]
    if group["name"] != "" && Group.where(name: group["name"]).first.nil?
      @group = Group.create(name: group["name"], description: group["desc"])
    end

    redirect_to groups_path, turbolinks: false
  end

  def show
    @group = Group.find(params[:id])
    #SELECT user2_groups.user_id,user2_groups.group_id,users.email 
    #FROM users 
    #LEFT JOIN user2_groups ON user2_groups.group_id = (passed id) AND user2_groups.user_id = users.id 
    #WHERE user2_groups.user_id IS NOT NULL;
    @members = User.select("user2_groups.user_id,user2_groups.group_id,users.email").joins("LEFT JOIN user2_groups ON user2_groups.group_id = #{params[:id]} AND user2_groups.user_id = users.id").where("user2_groups.user_id IS NOT NULL")
    
    #SELECT user2_groups.user_id,user2_groups.group_id,users.email 
    #FROM users 
    #LEFT JOIN user2_groups ON user2_groups.group_id = 1 AND user2_groups.user_id = users.id 
    #WHERE user2_groups.user_id IS NULL;
    @nonmembers = User.select("users.id, user2_groups.group_id, users.email").joins("LEFT JOIN user2_groups ON user2_groups.group_id = #{params[:id]} AND user2_groups.user_id = users.id").where("user2_groups.group_id IS NULL")
    respond_with(@group)
  end

  def edit
    @group = Group.find(params[:id])
    Group.where(:id => params[:id]).first
  end

  def update
    @group = Group.find(params[:group][:id])
    @group.update(group_params)
    redirect_to action: "index"
  end

  def destroy
    group = Group.find(params[:id])
    if group.id != 1 && Instance2Group.where(group_id: group.id).first.nil? && User2Group.where(group_id: group.id).first.nil?
      group.destroy
    end
    redirect_to groups_path
  end

  def deletegroup
    if params[:id] == 1
      redirect_to action: 'index' and exit
    end
    if Group.where(id: params[:id]).first == Group.where(id: 1).first
      redirect_to action: 'index' and return
    end
    assocList = []
    Instance2Group.where(group_id: params[:id]).each do |assoc|
      ec2 = Aws::EC2::Resource.new(region: REGION)
      id = assoc.instanceID
      gid = assoc.group_id
      inst = ec2.instance(id)
      sgRemovalList = []
      bool = false
      User2Group.where(group_id: gid).each do |assoc|
        bool = false
        User.where(id: assoc.user_id).each do |user|
          if !User2InstanceMap.where(user_email: user.email, instanceID: id).first.nil?
            bool = true
            break
          end
          User2Group.where(user_id: user.id).each do |assoc2|
            if assoc2 == assoc
              next
            end
            if !Instance2Group.where(group_id: assoc2.group_id, instanceID: id).first.nil?
              bool = true
              break
            end
          end
          if bool == false
            sgRemovalList.push user
          end
        end
      end
      sgRemovalList.each do |user|
        email = user.email
        user_group = ec2.security_groups(filters: [{ name: 'group-name', values: [email] }, { name: 'vpc-id', values: [inst.vpc_id] }]).first
        network_interfaces = inst.network_interfaces
        # Check security groups attached to each network interface
        network_interfaces.each do |network_interface|
          sgs = []
          network_interface.groups.each do |group|
          sgs.push group.group_id
          end

          # add current user security group on if it isn't already included
          sgs.delete(user_group.group_id) if sgs.include? user_group.group_id

          # add default SG if the sgs list is empty
          if sgs.blank?
            sgs.push ec2.security_groups(filters: [{ name: 'group-name', values: ['default'] }, { name: 'vpc-id', values: [inst.vpc_id] }]).first.group_id
          end

          # Update the security groups associated with the interface
          network_interface.modify_attribute({  groups: sgs })
        end
      end
	    assocList.push assoc
    end
    User2Group.where(group_id: params[:id]).each do |assoc|
      assocList.push assoc
    end
    Secret2Group.where(group_id: params[:id]).each do |assoc|
      assocList.push assoc
    end
    assocList.each do |assoc|
      assoc.destroy
    end
    group = Group.find(params[:id])
    group.destroy

    redirect_to groups_path
  end

  def createuser2group
    group = Hash("group" => params[:group], "userid" => params[:userid])
    if  User2Group.where(user_id: group["userid"], group_id: group["group"]).first.nil?
      @assoc = User2Group.create(user_id: group["userid"], group_id: group["group"])
      Instance2Group.where(group_id: group["group"]).each do |assoc|
        user = User.where(id: group["userid"]).first
        id = assoc.instanceID
	      email = user.email
        user_ip = "#{user.current_sign_in_ip}/32"
        inst = @ec2.instance(id)
        user_group = @ec2.security_groups(filters: [{ name: 'group-name', values: [email] }, { name: 'vpc-id', values: [inst.vpc_id] }]).first
        network_interfaces = inst.network_interfaces

        if !user_group.nil?
          # Check security groups attached to each network interface
          network_interfaces.each do |network_interface|
            sgs = []
            network_interface.groups.each do |group|
              sgs.push group.group_id
            end

            # add current user security group on if it isn't already included
            sgs.push user_group.group_id unless sgs.include? user_group.group_id

            # Update the security groups associated with the interface
            network_interface.modify_attribute({ groups: sgs })
          end
        else
          # Create a new blank security group
          user_group = @ec2.create_security_group({
            group_name: email,
            description: 'Security group for ' + email,
            vpc_id: getVPC
          })
          user_group.create_tags({ tags: [{ key: 'Owner', value: 'cssp' }] })

          # populate the security group
          user_group.authorize_ingress({
            ip_permissions: [{
              ip_protocol: 'tcp',
              from_port: 0,
              to_port: 65_355,
              ip_ranges: [{
                cidr_ip: user_ip
              }]
            }]
          })

          user_group.authorize_ingress({
            ip_permissions: [{
              ip_protocol: 'udp',
              from_port: 0,
              to_port: 65_355,
              ip_ranges: [{
                cidr_ip: user_ip
              }]
            }]
          })
          # Check security groups attached to each network interface
          network_interfaces.each do |network_interface|
            sgs = []
            network_interface.groups.each do |group|
              sgs.push group.group_id
            end

            # add current user security group on if it isn't already included
            sgs.push user_group.group_id unless sgs.include? user_group.group_id

            # Update the security groups associated with the interface
            network_interface.modify_attribute({ groups: sgs })
          end
        end
      end
    end
    redirect_to request.path
  end

  def deleteuser2group
    group = Hash("group" => params[:group], "userid" => params[:userid])
    @assoc = User2Group.where(user_id: group["userid"], group_id: group["group"]).first
    if @assoc.id != 1
      @assoc.destroy
    end
    redirect_to request.path
  end


  private
    def set_account
      @user = User.find_by(params[:email])
    end

    def group_params
      params.require(:group).permit(:name,:description)
    end
end
