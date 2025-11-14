require "aws-sdk-ec2"

class UserInstancesController < ApplicationController
  before_action :authenticate_user!
  before_action do
    redirect_to new_user_session_path unless current_user
  end

  def index
    @instance_max_time = $INSTANCE_LENGTH
    update_sg
    @user_ip_addr = "#{current_user.current_sign_in_ip}/32"
  end

  def show
    update_sg
    @user_ip_addr = "#{current_user.current_sign_in_ip}/32"
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    maps = []
    Instance2User.where(user_email: current_user.email).each do |map|
      maps.push map
    end
    User2Group.where(user_id: current_user.id).each do |group|
      Instance2Group.where(group_id: group.group_id).each do |assoc|
        maps.push assoc
      end
    end
    bool = 0
    maps.each do |map|
      if params[:id] == map.instance_id
        bool = 1
        break
      end
    end
    if bool == 0
      redirect_to action: "index"
    else
      @blueinstance = ec2.instance(params[:id])
      @assoc = []
      Secret2Ami.where(:ami_id => @blueinstance.image_id).each do |assoc|
        @assoc.push [Secret.where(id: assoc.secret_id), assoc.instructions]
      end
    end
  end

  def start
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    awsinstance = ec2.instance(params[:id])
    awsinstance.start
    redirect_to action: "show", id: params[:id]
  end

  def stop
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    awsinstance = ec2.instance(params[:id])
    if awsinstance.state.code == 16
      awsinstance.stop
    end
    redirect_to action: "show", id: params[:id]
  end

  #Allow user to remake an instance
  def reset
    redirect_to action: "index"
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    #Original Instance Data
    awsinstance = ec2.instance(params[:id])
    image = awsinstance.image_id
    type = awsinstance.instance_type
    subnet = awsinstance.subnet_id
    nametag = awsinstance.tags.select { |tag| tag.key == "Description" }.first.try(:value)
    email = nil

    user2_instance_map = Instance2User.all
    for map in user2_instance_map
      if map.instance_id == params[:id]
        email = map.user_email
      end
    end

    #Terminate the old instance and its associations
    user2_instance_map.each do |map|
      #If instance listed in map matches instance to terminate
      if map.instance_id != nil && map.instance_id == awsinstance.id
        #Find and destory mapping
        newmap = Instance2User.find(map.id)
        newmap.destroy
      end
    end
    group2_instance_map = Instance2Group.all
    group2_instance_map.each do |map|
      #If instance listed in map matches instance to terminate
      if map.instance_id != nil && map.instance_id == awsinstance.id
        #Find and destory mapping
        newmap = Instance2Group.find(map.id)
        newmap.destroy
      end
    end
    awsinstance.terminate

    #Create duplicate instance
    runner = InstancesController.new
    runner.params = { :amiType => type, :subnetAssociation => subnet, :selectedAMI => image, :instanceAssociation => email, :instname => nametag, :redirect => "NO" }
    runner.add
  end

  def update_sg
    user_ip = "#{current_user.current_sign_in_ip}/32"
    @ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])

    # Iterate over the user's instance maps
    @user2_instance_maps = []
    Instance2User.where(user_email: current_user.email).each do |map|
      @user2_instance_maps.push map
    end
    bool = true
    User2Group.where(user_id: current_user.id).each do |group|
      Instance2Group.where(group_id: group.group_id).each do |assoc|
        @user2_instance_maps.each do |map|
          if map.instance_id == assoc.instance_id
            bool = false
            break
          end
        end
        if bool == true
          @user2_instance_maps.push assoc
        end
      end
    end
    @secrets = []
    Secret2User.where(user_id: current_user.id).each do |user2|
      #add user2 association to the secret
      @secrets.push Secret.where(id: user2.secret_id)
    end
    User2Group.where(user_id: current_user.id).each do |user2|
      Secret2Group.where(group_id: user2.group_id).each do |group2|
        #add user2 association to the secret
        if !@secrets.include?(Secret.where(id: group2.secret_id))
          @secrets.push Secret.where(id: group2.secret_id)
        end
      end
    end

    @user2_instance_maps.each do |user2_instance_map|
      bool = false
      awsinstance = @ec2.instance(user2_instance_map.instance_id)
      network_interfaces = awsinstance.network_interfaces
      user_group = @ec2.security_groups(filters: [{ name: "group-name", values: [current_user.email] }, { name: "vpc-id", values: [awsinstance.vpc_id] }]).first

      #if the group doesn't exist, create a new one
      if user_group.nil?
        # Create a new blank security group
        user_group = @ec2.create_security_group({
          group_name: current_user.email,
          description: "Security group for " + current_user.email,
          vpc_id: awsinstance.vpc_id,
        })
        user_group.create_tags({ tags: [{ key: "Owner", value: "cssp" }] })

        # populate the security group
        user_group.authorize_ingress({
          ip_permissions: [{
            ip_protocol: "tcp",
            from_port: 0,
            to_port: 65355,
            ip_ranges: [{
              cidr_ip: user_ip,
            }],
          }],
        })

        user_group.authorize_ingress({
          ip_permissions: [{
            ip_protocol: "udp",
            from_port: 0,
            to_port: 65355,
            ip_ranges: [{
              cidr_ip: user_ip,
            }],
          }],
        })
      end

      if user_group.present?
        user_group.ip_permissions.each do |rule|
          if !rule["ip_ranges"].blank?
            rule["ip_ranges"].each do |index|
              if index.description == nil
                user_group.revoke_ingress({
                  ip_permissions: [{
                    from_port: rule["from_port"],
                    ip_protocol: rule["ip_protocol"],
                    to_port: rule["to_port"],
                    ip_ranges: [{
                      cidr_ip: rule["ip_ranges"][0]["cidr_ip"],
                    }],
                  }],
                })
              end
            end
          elsif !rule["ipv_6_ranges"].blank?
            rule["ipv_6_ranges"].each do |index|
              if index.description == nil
                user_group.revoke_ingress({
                  ip_permissions: [{
                    from_port: rule["from_port"],
                    ip_protocol: rule["ip_protocol"],
                    to_port: rule["to_port"],
                    ipv_6_ranges: [{
                      cidr_ipv_6: rule["ipv_6_ranges"][0]["cidr_ipv_6"],
                    }],
                  }],
                })
              end
            end
          elsif !rule["user_id_group_pairs"].blank?
            rule["user_id_group_pairs"].each do |index|
              if index.description == nil
                user_group.revoke_ingress({
                  ip_permissions: [{
                    from_port: rule["from_port"],
                    ip_protocol: rule["ip_protocol"],
                    to_port: rule["to_port"],
                    user_id_group_pairs: [{
                      group_id: rule["user_id_group_pairs"][0]["group_id"],
                    }],
                  }],
                })
              end
            end
          end
        end

        user_group.authorize_ingress({
          ip_permissions: [{
            ip_protocol: "tcp",
            from_port: 0,
            to_port: 65355,
            ip_ranges: [{
              cidr_ip: user_ip,
            }],
          }],
        })

        user_group.authorize_ingress({
          ip_permissions: [{
            ip_protocol: "udp",
            from_port: 0,
            to_port: 65355,
            ip_ranges: [{
              cidr_ip: user_ip,
            }],
          }],
        })
      end

      # Check security groups attached to each network interface
      network_interfaces.each do |network_interface|
        sgs = []
        network_interface.groups.each do |group|
          sgs.push group.group_id
        end

        # add current user security group on if it isn't already included
        if !sgs.include? user_group.group_id
          sgs.push user_group.group_id
        end

        # Update the security groups associated with the interface
        network_interface.modify_attribute({
          groups: sgs,
        })
      end
    end
  end

end
