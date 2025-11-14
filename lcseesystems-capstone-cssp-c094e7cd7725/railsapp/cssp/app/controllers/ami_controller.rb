class AmiController < ApplicationController
  before_action :authenticate_user!
  before_action do
    redirect_to new_user_session_path unless current_user && !User2Group.where(user_id: current_user.id, group_id: 1).first.nil?
  end

  def index
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @AMIList = getAMI
    @SubnetList = getSubnets
  end

  #Set the value of the instance timer
  def setGlobalTimer
    timer = params[:timer]
    $INSTANCE_LENGTH = timer["length"].to_i
    redirect_to action: "index"
  end

  #Create instance for single user
  def newUser
    if params[:subnetAssociation] == "newsubnet"
      email = params[:instanceAssociation]
      #Create new subnet
      newsubnet = VpcController.new
      newsubnet.params = { :auto_subnet => {:vpcid => params[:vpcid], :subnet_name => params[:subnet_name], :subnet_mask => params[:subnet_mask], :closed_subnet => params[:closed_subnet], :AMI => "AMI"}}
      subnetid = newsubnet.createSubnetAutoNet

      if subnetid == nil
        redirect_to action: "newInstance", :foundCIDR => "no_cidr_found"
        return
      else
        #Create new instance with new subnet
        runner = InstancesController.new
        runner.params = { :instname => params[:instname], :amiType => params[:amiType], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI], :instanceAssociation => email, :redirect => "NO" }
        runner.add
                if params[:instname2] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname2], :amiType => params[:amiType2], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI2], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname3] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname3], :amiType => params[:amiType3], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI3], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname4] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname4], :amiType => params[:amiType4], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI4], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname5] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname5], :amiType => params[:amiType5], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI5], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname6] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname6], :amiType => params[:amiType6], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI6], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
      end
    else
      email = params[:instanceAssociation]
      runner = InstancesController.new
      runner.params = { :instname => params[:instname], :amiType => params[:amiType], :subnetAssociation => params[:subnetAssociation], :selectedAMI => params[:selectedAMI], :instanceAssociation => email, :redirect => "NO" }
      runner.add
                if params[:instname2] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname2], :amiType => params[:amiType2], :subnetAssociation => params[:subnetAssociation], :selectedAMI => params[:selectedAMI2], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname3] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname3], :amiType => params[:amiType3], :subnetAssociation => params[:subnetAssociation], :selectedAMI => params[:selectedAMI3], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname4] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname4], :amiType => params[:amiType4], :subnetAssociation => params[:subnetAssociation], :selectedAMI => params[:selectedAMI4], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname5] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname5], :amiType => params[:amiType5], :subnetAssociation => params[:subnetAssociation], :selectedAMI => params[:selectedAMI5], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname6] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname6], :amiType => params[:amiType6], :subnetAssociation => params[:subnetAssociation], :selectedAMI => params[:selectedAMI6], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
    end
    redirect_to instances_path()
  end

  #Create instances for each group member
  def newGroup
    #New subnet for entire group
    if params[:subnetAssociationGroup] == "newsubnet"
      #Create new subnet
      newsubnet = VpcController.new
      newsubnet.params = { :auto_subnet => {:vpcid => params[:vpcid], :subnet_name => params[:subnet_name], :subnet_mask => params[:subnet_mask_group1], :closed_subnet => params[:closed_subnet], :AMI => "AMI"}}
      subnetid = newsubnet.createSubnetAutoNet

      if subnetid == nil
        redirect_to action: "newInstance", :foundCIDR => "no_cidr_found"
        return
      else
        #Create new instances with new subnet
        group = params[:gid]
        gid = Group.where(:name => group).first.id
        User2Group.where(:group_id => gid).each do |assoc|
          uid = assoc.user_id
          user = User.where(:id => uid).first
          email = user.email
          runner = InstancesController.new
          runner.params = { :instname => params[:instname], :amiType => params[:amiType], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI], :instanceAssociation => email, :redirect => "NO" }
          runner.add
                if params[:instname2] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname2], :amiType => params[:amiType2], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI2], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname3] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname3], :amiType => params[:amiType3], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI3], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname4] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname4], :amiType => params[:amiType4], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI4], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname5] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname5], :amiType => params[:amiType5], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI5], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname6] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname6], :amiType => params[:amiType6], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI6], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
        end
      end
    #New subnet for each group member
    elsif params[:subnetAssociationGroup] == "newsubnetforeach"
      group = params[:gid]
      gid = Group.where(:name => group).first.id
      vpcid = params[:vpcid]
      mask = params[:subnet_mask_group2]
      closed = params[:closed_subnet]

      #Test there are enough subnets for the whole group
      size = 0
      User2Group.where(:group_id => gid).each do |assoc|
        size = size + 1
      end
      sizeTest = VpcController.new
      available_subnets_size = sizeTest.generate_next_subnet(vpcid, mask.to_i, true)

      if available_subnets_size.nil? || size > available_subnets_size
        redirect_to action: "newInstance", :lackSpace => "no_space"
        return
      else
        #Loop through each group member and create a subnet and an instance
        User2Group.where(:group_id => gid).each do |assoc|
          uid = assoc.user_id
          user = User.where(:id => uid).first
          email = user.email
          #Create a new subnet
          newsubnet = VpcController.new
          newsubnet.params = { :auto_subnet => {:vpcid => vpcid, :subnet_name => email, :subnet_mask => mask, :closed_subnet => closed, :AMI => "AMI"}}
          subnetid = newsubnet.createSubnetAutoNet
          #Create a new instance
          runner = InstancesController.new
          runner.params = { :instname => params[:instname], :amiType => params[:amiType], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI], :instanceAssociation => email, :redirect => "NO" }
          runner.add
                 if params[:instname2] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname2], :amiType => params[:amiType2], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI2], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname3] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname3], :amiType => params[:amiType3], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI3], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname4] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname4], :amiType => params[:amiType4], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI4], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname5] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname5], :amiType => params[:amiType5], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI5], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname6] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname6], :amiType => params[:amiType6], :subnetAssociation => subnetid, :selectedAMI => params[:selectedAMI6], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
        end
      end
      #Existing subnet chosen
    else
      group = params[:gid]
      gid = Group.where(:name => group).first.id
      User2Group.where(:group_id => gid).each do |assoc|
        uid = assoc.user_id
        user = User.where(:id => uid).first
        email = user.email
        runner = InstancesController.new
        runner.params = { :instname => params[:instname], :amiType => params[:amiType], :subnetAssociation => params[:subnetAssociationGroup], :selectedAMI => params[:selectedAMI], :instanceAssociation => email, :redirect => "NO" }
        runner.add
                if params[:instname2] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname2], :amiType => params[:amiType2], :subnetAssociation => params[:subnetAssociationGroup], :selectedAMI => params[:selectedAMI2], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname3] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname3], :amiType => params[:amiType3], :subnetAssociation => params[:subnetAssociationGroup], :selectedAMI => params[:selectedAMI3], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname4] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname4], :amiType => params[:amiType4], :subnetAssociation => params[:subnetAssociationGroup], :selectedAMI => params[:selectedAMI4], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname5] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname5], :amiType => params[:amiType5], :subnetAssociation => params[:subnetAssociationGroup], :selectedAMI => params[:selectedAMI5], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
                if params[:instname6] != ""
          runner = InstancesController.new
          runner.params = { :instname => params[:instname6], :amiType => params[:amiType6], :subnetAssociation => params[:subnetAssociationGroup], :selectedAMI => params[:selectedAMI6], :instanceAssociation => email, :redirect => "NO" }
          runner.add
        end
      end
    end
    redirect_to instances_path()
  end

  def destroy
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @image_id = params[:id]
    ec2Image = ec2.image(@image_id)
    ec2Image.deregister({})
    redirect_to action: "index"
  end

  def createImage
    # Get id, name, description, from form
    # Send info to create image
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @AMIList = getAMI
    image = params[:image]

    @awsinstance = ec2.instance(image["id"])

    @awsinstance.create_image({
      description: image["description"],
      name: image["name"],
      no_reboot: true,
      tag_specifications: [
        {
          resource_type: "image",
          tags: [
            {
              key: "Owner",
              value: "cssp",
            },
            {
              key: "tenantID",
              value: ENV["TENANT_ID"],
            },
            {
              key: "Name",
              value: image["name"],
            },
          ],
        },
      ],
    })
    redirect_to action: "index"
  end

  def updateImage
    @AMIList = getAMI
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @image = params[:image]
    ec2Image = ec2.image(@image["id"])
    ec2Image.modify_attribute({
      attribute: "description",
      value: @image["description"],
    })
    ec2Image.create_tags(tags: [{ key: "Name", value: @image["name"] }])
    redirect_to action: "index"
  end

  def instanceFromAMI
    @AMIList = getAMI
    @SubnetList = getSubnets
    @vpcs = getVPC

    #Subnet Error Handling
    @foundCIDR = nil

    if params[:foundCIDR] != nil
      @foundCIDR = params[:foundCIDR]
    end
  end

  def newInstance
    if params[:created] != nil
      @created = params[:created]
    end
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @AMIList = getAMI
    @SubnetList = getSubnets
    @Users = User.all
    @Groups = Group.all
    @Vpc = ec2
    @vpcs = getVPC

    #Subnet Error Handling
    @foundCIDR = nil
    @lackSpace = nil

    if params[:foundCIDR] != nil
      @foundCIDR = params[:foundCIDR]
    end
    if params[:lackSpace] != nil
      @lackSpace = params[:lackSpace]
    end
  end

  def createInstanceFromAMI
    @AMIList = getAMI
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @image = params[:image]
    if params[:subnetAssociation] == "newsubnet"
      #Create new subnet
      newsubnet = VpcController.new
      newsubnet.params = { :auto_subnet => {:vpcid => params["vpcid"], :subnet_name => params["subnet_name"], :subnet_mask => params["subnet_mask"], :closed_subnet => params["closed_subnet"], :AMI => "AMI" } }
      subnetid = newsubnet.createSubnetAutoNet

      if subnetid == nil
        redirect_to action: "instanceFromAMI", :foundCIDR => "no_cidr_found"
        return
      else
        #Associate the security group
        sg_association = ec2.security_groups({ filters: [{ name: "group-name", values: ["default"] }, { name: "vpc-id", values: [ec2.subnet(subnetid).vpc_id] }] }).first.id
      end
    else
      sg_association = ec2.security_groups({ filters: [{ name: "group-name", values: ["default"] }, { name: "vpc-id", values: [ec2.subnet(params[:subnetAssociation]).vpc_id] }] }).first.id
    end
    # Lets make sure the key does not exist, if it does, present a popup
    begin
      key_pairs = ec2.key_pairs({
        filters: [
          {
            name: "key-name",
            values: [@image["name"]],
          },
        ],
        key_names: [@image["name"]],
      }).first
    rescue Aws::EC2::Errors::InvalidKeyPairNotFound
    end

    if key_pairs.nil?
      # Key does not exist, import it!
    else
      # Key exists
      key_pairs.delete
    end

    ec2.import_key_pair({
      key_name: @image["name"],
      public_key_material: @image["publicKeyContents"],
    })
    if params[:subnetAssociation] == "newsubnet"
      #Create instance with new subnet
      instance = ec2.create_instances({
        image_id: @image["id"],
        subnet_id: subnetid,
        instance_type: @image["amiType"],
        user_data: "csspserver",
        security_group_ids: [sg_association],
        key_name: @image["name"],
        min_count: "1",
        max_count: "1",
      })
    else
      instance = ec2.create_instances({
        image_id: @image["id"],
        subnet_id: params[:subnetAssociation],
        instance_type: @image["amiType"],
        user_data: "csspserver",
        security_group_ids: [sg_association],
        key_name: @image["name"],
        min_count: "1",
        max_count: "1",
      })
    end
    instance.batch_create_tags({
      tags: [
        { key: "Owner", value: "cssp" },
        { key: "Description", value: @image["instname"] },
        { key: "Name", value: "csspinstance" },
        { key: "tenantID", value: ENV["TENANT_ID"] },
      ],
    })
    redirect_to instances_path()
  end
end
