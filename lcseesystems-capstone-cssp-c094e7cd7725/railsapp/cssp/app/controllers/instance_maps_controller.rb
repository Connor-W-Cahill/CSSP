class InstanceMapsController < ApplicationController
  before_action :set_user2_instance_map, only: %i[show edit update destroy]

  before_action :authenticate_user!
  before_action do
    redirect_to new_user_session_path unless current_user && !User2Group.where(user_id: current_user.id, group_id: 1).first.nil?
  end

  respond_to :html

  def index
    @Users = User.all
    @Groups = Group.all
    @awsinstances = getInst
    @instance_maps = Instance2User.new

    @user2_instance_maps = Instance2User.all
    @instance2_groups = Instance2Group.all
    respond_with(@user2_instance_maps, @instance2_groups)
  end

  def new
    @Users = User.all
    @Groups = Group.all
    @instances = Instance.all
    ec2 = Aws::EC2::Resource.new(region: REGION)
    @awsinstances = getInst
    @user2_instance_maps = User2InstanceMap.all
    @user2_instance_map = User2InstanceMap.new
    respond_with(@user2_instance_map, @user2_instance_maps, @awsinstances)
  end

  def edit
    @Users = User.all
    @Groups = Group.all
    @awsinstances = getInst
  end

  def create
    unless params[:instance_map][:instance_id].blank?
      if params[:groupinstance] == "User"
        if Instance2User.where(instance_map_params).first.nil?
          @user2_instance_map = Instance2User.new(instance_map_params)
          @user2_instance_map.save
          id = @user2_instance_map.instance_id
          email = @user2_instance_map.user_email
          user = User.where(email: email).first
          user_ip = "#{user.current_sign_in_ip}/32"
          ec2 = Aws::EC2::Resource.new(region: REGION)
          inst = ec2.instance(id)
          user_group = ec2.security_groups(filters: [{ name: "group-name", values: [email] }, { name: "vpc-id", values: [inst.vpc_id] }]).first
          network_interfaces = inst.network_interfaces
          vpc_id = inst.vpc_id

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
              network_interface.modify_attribute({
                groups: sgs,
              })
            end
          else
            # Create a new blank security group
            user_group = ec2.create_security_group({
              group_name: email,
              description: "Security group for " + email,
              vpc_id: vpc_id,
            })
            user_group.create_tags({ tags: [{ key: "Owner", value: "cssp" }] })

            # populate the security group
            user_group.authorize_ingress({
              ip_permissions: [{
                ip_protocol: "tcp",
                from_port: 0,
                to_port: 65_355,
                ip_ranges: [{
                  cidr_ip: user_ip,
                }],
              }],
            })

            user_group.authorize_ingress({
              ip_permissions: [{
                ip_protocol: "udp",
                from_port: 0,
                to_port: 65_355,
                ip_ranges: [{
                  cidr_ip: user_ip,
                }],
              }],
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
              network_interface.modify_attribute({
                groups: sgs,
              })
            end
          end
        end
      elsif params[:groupinstance] == "Group"
        if Instance2Group.where(group: Group.where(id: params[:instance2_group]).first, instance_id: params[:instance_map][:instance_id]).first.nil?
          @instance2_group = Instance2Group.create(group: Group.where(id: params[:instance2_group]).first, instance_id: params[:instance_map][:instance_id])
          @instance2_group.save
          id = params[:instance_map][:instance_id]
          @ec2 = Aws::EC2::Resource.new(region: REGION)
          assocList = User2Group.where(group_id: params[:instance2_group]).all
          logger.info "#{assocList}"
          userList = []
          assocList.each do |assoc|
            userList.push User.where(id: assoc.user_id).first
          end
          logger.info "#{userList}"
          userList.each do |user|
            email = user.email
            user_ip = "#{user.current_sign_in_ip}/32"
            inst = @ec2.instance(id)
            user_group = @ec2.security_groups(filters: [{ name: "group-name", values: [email] }, { name: "vpc-id", values: [inst.vpc_id] }]).first
            network_interfaces = inst.network_interfaces
            vpc_id = @ec2.instance(id).vpc_id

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
                network_interface.modify_attribute({
                  groups: sgs,
                })
              end
            else
              # Create a new blank security group
              user_group = @ec2.create_security_group({
                group_name: email,
                description: "Security group for " + email,
                vpc_id: vpc_id,
              })
              user_group.create_tags({ tags: [{ key: "Owner", value: "cssp" }] })

              # populate the security group
              user_group.authorize_ingress({
                ip_permissions: [{
                  ip_protocol: "tcp",
                  from_port: 0,
                  to_port: 65_355,
                  ip_ranges: [{
                    cidr_ip: user_ip,
                  }],
                }],
              })

              user_group.authorize_ingress({
                ip_permissions: [{
                  ip_protocol: "udp",
                  from_port: 0,
                  to_port: 65_355,
                  ip_ranges: [{
                    cidr_ip: user_ip,
                  }],
                }],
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
                network_interface.modify_attribute({
                  groups: sgs,
                })
              end
            end
          end
        end
      end
    end
    redirect_to action: "index"
  end

  def update
    @user2_instance_map.update(user2_instance_map_params)
    redirect_to action: "index"
  end

  def destroy
    id = @user2_instance_map.instance_id
    #Circumvent "ghost" associations created from instance creation bugs where id is null
    if id == nil
      @user2_instance_map.destroy
      redirect_to request.path
    else
      email = @user2_instance_map.user_email
      ec2 = Aws::EC2::Resource.new(region: REGION)
      inst = ec2.instance(id)
      User2Group.where(user_id: User.where(email: email).first.id).each do |assoc|
        #If an instance is terminated but the association still exists
        if Instance2Group.where(group_id: assoc.group_id, instance_id: id).first.nil?
          @user2_instance_map.destroy
          redirect_to request.path
          return
        end
      end
      if inst != nil
        user_group = ec2.security_groups(filters: [{ name: "group-name", values: [email] }, { name: "vpc-id", values: [inst.vpc_id] }]).first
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
            sgs.push ec2.security_groups(filters: [{ name: "group-name", values: ["default"] }, { name: "vpc-id", values: [inst.vpc_id] }]).first.group_id
          end

          # Update the security groups associated with the interface
          network_interface.modify_attribute({
            groups: sgs,
          })
        end
      end
      @user2_instance_map.destroy
      redirect_to request.path
    end
  end

  def destroyInstance2
    assocID = params[:id]
    id = params[:instance_id]
    gid = params[:gid]
    ec2 = Aws::EC2::Resource.new(region: REGION)
    inst = ec2.instance(id)
    sgRemovalList = []
    bool = false
    User2Group.where(group_id: gid).each do |assoc|
      bool = false
      User.where(id: assoc.user_id).each do |user|
        #Debugging Note: If an instance is terminated but the association still exists, remove the "!" and remove the association.
        if !Instance2User.where(user_email: user.email, instance_id: id).first.nil?
          bool = true
          break
        end
        User2Group.where(user_id: user.id).each do |assoc2|
          if assoc2 == assoc
            next
          end
          if !Instance2Group.where(group_id: assoc2.group_id, instance_id: id).first.nil?
            bool = true
            break
          end
        end
        if bool == false
          sgRemovalList.push user
        end
      end
    end
    if inst != nil
      sgRemovalList.each do |user|
        email = user.email
        user_group = ec2.security_groups(filters: [{ name: "group-name", values: [email] }, { name: "vpc-id", values: [inst.vpc_id] }]).first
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
            sgs.push ec2.security_groups(filters: [{ name: "group-name", values: ["default"] }, { name: "vpc-id", values: [inst.vpc_id] }]).first.group_id
          end

          # Update the security groups associated with the interface
          network_interface.modify_attribute({
            groups: sgs,
          })
        end
      end
    end
    logger.info @tmp = Instance2Group.where(id: assocID).first.delete
    redirect_to request.path
  end

  private

  def set_user2_instance_map
    @user2_instance_map = Instance2User.find(params[:id])
  end

  def instance_map_params
    params.require(:instance_map).permit(:user_email, :instance_id)
  end

  # def user2_instance_map_params
  #   params.require(:user2_instance_map).permit(:user_email, :instanceID)
  # end

  # def instance2_group_params
  #   params.require(:user2_instance_map).permit(:group, :instanceID)
  # end
end
