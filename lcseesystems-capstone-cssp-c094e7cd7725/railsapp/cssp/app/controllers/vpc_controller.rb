class VpcController < ApplicationController
  before_action :authenticate_user!
  before_action do
    redirect_to new_user_session_path unless current_user && !User2Group.where(user_id: current_user.id, group_id: 1).first.nil?
  end

  # ---------- Front-end Methods ----------

  # List the VPCs
  # If a VPC cannot be deleted, display a warning
  # Params:
  # * region
  # * VPC deletion failure
  def index
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @vpcs = getVPC
    @SUBNETList = getSubnets
    @Users = User.all
    @deleteVPCFail = nil

    if params[:deleteVPCFail] != nil
      @deleteVPCFail = params[:deleteVPCFail]
    end
  end

  # List the subnets and security groups of a VPC
  # If a subnet cannot be deleted, display a warning
  # If a security group cannot be deleted, display a warning
  # Params
  # * region
  # * vpc id
  # * subnet CIDR
  # * subnet dependencies
  # * security group dependencies
  # * security group is default
  # * security group is internal
  def show
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @vpc = ec2.vpc(params[:id].chomp)
    @subnets = @vpc.subnets
    @sg = @vpc.security_groups

    #Subnet error checking
    @foundCIDR = nil

    if params[:foundCIDR] != nil
      @foundCIDR = params[:foundCIDR]
    end

    #Security group error checking
    @deleteSubFail = nil
    @deleteSGFail = nil
    @sgDefault = nil
    @sgInternal = nil


    if params[:subDependents] != nil
      @deleteSubFail = params[:subDependents]
    end
    if params[:sgDependents] != nil
      @deleteSGFail = params[:sgDependents]
    end
    if params[:sgDefault] != nil
      @sgDefault = params[:sgDefault]
    end
    if params[:sgInternal] != nil
      @sgInternal = params[:sgInternal]
    end
  end

  # List the instances on a particular subnet
  def editNet
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @subnet = ec2.subnet(params[:netid].chomp)
  end

  # List the rules for a particular security group
  def editSG
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @group = ec2.security_group(params[:sgid].chomp)
    @group_list = []
    @vpc = ec2.vpc(@group.vpc_id)
    groups = ec2.vpc(@group.vpc_id).security_groups
    groups.each do |group|
      group.define_singleton_method(:id_with_name) do
        return "#{group.id} | #{group.group_name}"
      end
      @group_list.push group
    end
  end

# ---------- VPC Methods ----------

  #Create a new VPC
  # Params
  # * name
  # * description
  def newVPC
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @vpc = params[:vpc]
    existingVPC = ec2.vpcs({ filters: [{ name: "tag:Name", values: [@vpc["name"]] }] }).first
    if existingVPC.nil?
      vpc = ec2.create_vpc({ cidr_block: @vpc["cidr"] })
      if @vpc["description"].nil?
        vpc.create_tags({ tags: [
          { key: "Name", value: @vpc["name"] },
          { key: "Owner", value: "cssp" },
          { key: "Description", value: "Default VPC Description" },
          { key: "tenantID", value: ENV["TENANT_ID"] },
        ] })
      else
        vpc.create_tags({ tags: [
          { key: "Name", value: @vpc["name"] },
          { key: "Owner", value: "cssp" },
          { key: "Description", value: @vpc["description"] },
          { key: "tenantID", value: ENV["TENANT_ID"] },
        ] })
      end
      ec2.client.modify_vpc_attribute({
        enable_dns_support: {
          value: true,
        },
        vpc_id: vpc.id,
      })
      ec2.client.modify_vpc_attribute({
        enable_dns_hostnames: {
          value: true,
        },
        vpc_id: vpc.id,
      })
      sg = vpc.security_groups().first
      sg.create_tags({ tags: [
        { key: "Name", value: @vpc["name"] },
        { key: "Owner", value: "cssp" },
        { key: "tenantID", value: ENV["TENANT_ID"] },
      ] })

      igw = ec2.create_internet_gateway({ tag_specifications: [{ resource_type: "internet-gateway", tags: [{ key: "Owner", value: "cssp" }, { key: "Name", value: @vpc["name"] }] }] })
      vpc.attach_internet_gateway({ internet_gateway_id: igw.id })
      rt = vpc.route_tables().first
      rt.create_route({ destination_cidr_block: "0.0.0.0/0", gateway_id: igw.id })
      rt.create_tags({ tags: [{ key: "Name", value: @vpc["name"] }, { key: "Owner", value: "cssp" }] })
      acl = vpc.network_acls().first
      acl.create_tags({ tags: [{ key: "Name", value: @vpc["name"] }, { key: "Owner", value: "cssp" }] })

      vpcname = ec2.vpc(vpc.id)
      newsg = vpcname.create_security_group({ description: "Internal SG- DO NOT DELETE", group_name: "Internal" })
      newsg.create_tags({ tags: [
        { key: "Name", value: @vpc["name"] },
        { key: "Owner", value: "cssp" },
        { key: "internal", value: "1" },
      ] })
      newsg.authorize_ingress({ ip_permissions: [{ ip_protocol: "tcp", from_port: 0, to_port: 65535, ip_ranges: [{ cidr_ip: @vpc["cidr"], description: "internal ip range" }] }] })
      newsg.authorize_ingress({ ip_permissions: [{ ip_protocol: "udp", from_port: 0, to_port: 65535, ip_ranges: [{ cidr_ip: @vpc["cidr"], description: "internal ip range" }] }] })
      newsg.authorize_ingress({ ip_permissions: [{ ip_protocol: "icmp", from_port: -1, to_port: -1, ip_ranges: [{ cidr_ip: @vpc["cidr"], description: "internal ip range" }] }] })
    end
    redirect_to :controller => "vpc", :action => "index"
  end

  # Delete a VPC in its entirety
  # Params:
  # * vpc id
  def destroy
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @existingVPC = ec2.vpc(params[:id].chomp)
    deleteVPCFail = nil

    if @existingVPC.instances().first.nil?
      @existingVPC.internet_gateways().each do |igw|
        @existingVPC.detach_internet_gateway({ internet_gateway_id: igw.id })
        igw.delete()
      end

      @existingVPC.subnets().each do |net|
        net.delete()
      end

      @existingVPC.network_acls().each do |acl|
        if acl.is_default
          next
        else
          acl.delete()
        end
      end

      @existingVPC.security_groups(filters: [{ name: "tag:Owner", values: ["cssp"] }]).each do |sg|
        if sg.group_name != "default"
          sg.delete()
        end
      end

      @existingVPC.delete()
    else
      deleteVPCFail = @existingVPC.id
    end

    redirect_to :controller => "vpc", :action => "index", :deleteVPCFail => deleteVPCFail
  end

  # ---------- Subnet Methods ----------

  # Create new subnet from VPC Management page
  # Optionally limit the subnet's inbound traffic to itself by creating a private ACL it
  # Params:
  # * vpc id
  # * subnet cidr
  # * subnet name
  # * closed option
  def createSubnet
    @net = params[:net]

    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    vpc = ec2.vpc(@net["vpcid"])
    subnet = vpc.create_subnet({ cidr_block: @net["cidr"] })

    if @net["closed"] == "1"
      closedname = @net["name"] + "-PACL"
      subnet.create_tags({ tags: [
        { key: "Name", value: closedname },
        { key: "Owner", value: "cssp" },
        { key: "tenantID", value: ENV["TENANT_ID"] },
      ] })
    else
      subnet.create_tags({ tags: [
        { key: "Name", value: @net["name"] },
        { key: "Owner", value: "cssp" },
        { key: "tenantID", value: ENV["TENANT_ID"] },
      ] })
    end

    ec2.client.modify_subnet_attribute({
      map_public_ip_on_launch: {
        value: true,
      },
      subnet_id: subnet.id,
    })

    if @net["closed"] == "1"
      self.params = { :vpcid => @net["vpcid"], :cidr => @net["cidr"], :subnet => subnet.id }
      createClosedACL
    end

    redirect_to :controller => "vpc", :action => "show", :id => @net["vpcid"]
  end

  # Create new subnet by auto-generating the next available subnet cidr from the VPC's cidr
  # Optionally limit the subnet's inbound traffic to itself by creating a private ACL
  # Params:
  # * vpc id
  # * desired subnet mask
  # * closed option
  def createSubnetAutoNet
    @net = params[:auto_subnet]
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    client = Aws::EC2::Client.new(region: ENV["REGION"])
    vpc = ec2.vpc(@net["vpcid"])
    subnets = vpc.subnets()

    vpcCIDR = vpc.cidr_block.split(".")
    vpcMask = (vpcCIDR[3].split("/"))[1]
    subnetMask = "/" + @net["subnet_mask"]

    subnetCIDR = generate_next_subnet(@net["vpcid"], @net["subnet_mask"].to_i, false)

    if subnetCIDR == nil
      if @net["AMI"] == "AMI"
        return nil
      else
        redirect_to :controller => "vpc", :action => "show", :id => @net["vpcid"], :foundCIDR => "no_cidr_found"
      end
    else
      # Creating the subnet and other configurations
      subnet = vpc.create_subnet({ cidr_block: subnetCIDR })

      if @net["closed_subnet"] == "1"
        closedname = @net["subnet_name"] + "-PACL"
        subnet.create_tags({ tags: [
          { key: "Name", value: closedname },
          { key: "Owner", value: "cssp" },
          { key: "tenantID", value: ENV["TENANT_ID"] },
        ] })
      else
        subnet.create_tags({ tags: [
         { key: "Name", value: @net["subnet_name"] },
         { key: "Owner", value: "cssp" },
         { key: "tenantID", value: ENV["TENANT_ID"] },
        ] })
      end

      ec2.client.modify_subnet_attribute({
        map_public_ip_on_launch: {
         value: true,
       },
       subnet_id: subnet.id,
      })

      if @net["closed_subnet"] == "1"
       self.params = { :vpcid => @net["vpcid"], :cidr => subnetCIDR, :subnet => subnet.id }
       createClosedACL
      end

      if @net["AMI"] == "AMI"
        return subnet.id
      else
        redirect_to :controller => "vpc", :action => "show", :id => @net["vpcid"], :foundCIDR => subnetCIDR
      end
    end
  end

  # Generate Next Subnet (Credit: ChatGPT)
  # Params:
  # * VPC ID
  # * Subnet Mask
  def generate_next_subnet(vpcid, mask, size)
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    client = Aws::EC2::Client.new(region: ENV["REGION"])
    vpc = ec2.vpc(vpcid)
    subnets = client.describe_subnets()

    # Validate Subnet Mask is valid for the VPC CIDR Block
    vpc_ip = IPAddr.new(vpc.cidr_block)
    desired_mask = IPAddr.new("255.255.255.255") << (32 - mask)
    #Add checking that mask is in range for VPC in future
    if !(16..28).cover?(mask)
      return nil
    else
      # Generate the next subnet available in the VPC CIDR Block
      all_subnets = vpc_ip.to_range.step(2**(32 - mask)).map { |ip| IPAddr.new(ip.to_i, Socket::AF_INET)}
      taken_subnets = vpc.subnets.map { |subnet| IPAddr.new(subnet.cidr_block, Socket::AF_INET)}
      available_subnets = all_subnets.map(&:to_s) - taken_subnets.map(&:to_s)

      if available_subnets.any?
        if size
          return available_subnets.length
        else
          return available_subnets.first.to_s + "/#{mask}"
        end
      else
        return nil
      end
    end
  end

  # Creates an ACL and associates it to a subnet
  # No inbound traffic is accepted unless the source is from within the subnet
  # Params:
  # * vpc id
  # * subnet cidr
  # * subnet id
  def createClosedACL
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    vpc = ec2.vpc(params["vpcid"])
    network_acl = vpc.create_network_acl({
      tag_specifications: [
        {
          resource_type: "network-acl",
          tags: [
            { key: "Owner", value: "cssp" },
            { key: "Name", value: "private-acl" },
          ],
        },
      ],
    })

    #Create ingress rule to allow traffic from within the subnet
    network_acl.create_entry({
      cidr_block: params["cidr"],
      egress: false,
      protocol: "-1",
      rule_action: "allow",
      rule_number: 1,
    })

    #Create ingress rule to deny traffic from within the VPC
    network_acl.create_entry({
      cidr_block: vpc.cidr_block,
      egress: false,
      protocol: "-1",
      rule_action: "deny",
      rule_number: 2,
    })

    #Create ingress rule to allow external traffic
    network_acl.create_entry({
      cidr_block: "0.0.0.0/0",
      egress: false,
      protocol: "-1",
      rule_action: "allow",
      rule_number: 3,
    })

    #Create egress rule to allow all traffic out
    network_acl.create_entry({
      cidr_block: "0.0.0.0/0",
      egress: true,
      protocol: "-1",
      rule_action: "allow",
      rule_number: 1,
    })

    #Find the default ACL
    network_acls = vpc.network_acls
    default_acl = nil

    network_acls.each do |acl|
      if acl.is_default
        default_acl = acl
      end
    end

    #Find the subnet's original association with the default ACL
    associations = default_acl.associations
    originalAssoc = nil

    associations.each do |assoc|
      if assoc.subnet_id == params["subnet"]
        originalAssoc = assoc.network_acl_association_id
      end
    end

    #Associate the subnet with the new ACL
    network_acl.replace_association({
      association_id: originalAssoc,
    })
  end

  # Delete an existing subnet and its private ACL if it has one
  # Params:
  # * region
  # * subnet id
  def deleteSubnet
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @existingNet = ec2.subnet(params[:netid].chomp)
    vpc = ec2.vpc(@existingNet.vpc_id)
    instances = @existingNet.instances()
    subDependents = nil
    network_acls = vpc.network_acls
    doneACL = false
    privateACL = nil

    network_acls.each do |acl|
      associations = acl.associations

      associations.each do |assoc|
        if assoc.subnet_id == @existingNet.id
          if acl.is_default
            doneACL = true
          else
            privateACL = acl
            doneACL = true
          end
        end
        break if doneACL
      end
      break if doneACL
    end

    if instances.first().nil?
      @existingNet.delete()
      if privateACL != nil
        privateACL.delete()
      end
    else
      subDependents = @existingNet.id
    end

    redirect_to :controller => "vpc", :action => "show", :id => params[:id], :subDependents => subDependents
  end

  # ---------- Security Group Methods ----------

  # Create a new security group
  # Params
  # * vpcid
  # * name
  # * description
  def newSG
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @sgs = params[:sgs]
    vpcname = ec2.vpc(@sgs["vpcid"])
    newsg = vpcname.create_security_group({ description: @sgs["desc"], group_name: @sgs["name"] })
    newsg.create_tags({ tags: [
      { key: "Owner", value: "cssp" },
      { key: "Name", value: @sgs["name"] },
    ] })
    redirect_to :controller => "vpc", :action => "show", :id => @sgs["vpcid"]
  end

  # Delete an existing security group
  # Params:
  # * region
  # * security group id
  # * vpc id
  def deleteSG
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @existingSG = ec2.security_group(params[:sgid].chomp)
    vpc = ec2.vpc(params[:id])
    instances = vpc.instances()
    sgDefault = nil
    sgInternal = nil
    sgDependents = nil
    sgDone = false

    if @existingSG.group_name == "default"
      sgDefault = @existingSG.group_id
    elsif @existingSG.group_name == "Internal"
      sgInternal = @existingSG.group_id
    else
      instances.each do |inst|
        sgs = inst.security_groups

        sgs.each do |sg|
          if params[:sgid] == sg.group_id
            sgDone = true
            sgDependents = sg.group_id
          end
          break if sgDone
        end
        break if sgDone
      end
      if sgDependents.nil?
        @existingSG.delete()
      end
    end

    redirect_to :controller => "vpc", :action => "show", :id => params[:id], :sgDependents => sgDependents, :sgInternal => sgInternal, :sgDefault => sgDefault
  end

  # Create a rule for a security group
  def addRule
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @g = params[:new]
    g = ec2.security_group(@g["id"])
    if @g["type"] == "in"
      g.authorize_ingress({ ip_permissions: [{ ip_protocol: @g["protocolField"], from_port: @g["fromportField"], to_port: @g["toportField"], ip_ranges: [{ cidr_ip: @g["cidrip"], description: "custom" }] }] })
    elsif @g["type"] == "eg"
      g.authorize_egress({ ip_permissions: [{ ip_protocol: @g["protocolField"], from_port: @g["fromportField"], to_port: @g["toportField"], ip_ranges: [{ cidr_ip: @g["cidrip"], description: "custom" }] }] })
    end
    redirect_to vpc_editSG_path(@g["id"])
  end

  # Delete a rule from a security group
  def delRule
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @g = params[:new]
    g = ec2.security_group(@g["sgid"])
    if @g["from"] != "" && @g["to"] != ""
      if @g["type"] == "in"
        g.revoke_ingress({ cidr_ip: @g["cidr"], from_port: @g["from"], to_port: @g["to"], ip_protocol: @g["col"] })
      elsif @g["type"] == "in6"
        g.revoke_ingress({ ip_permissions: [{ ipv_6_ranges: [{ cidr_ipv_6: @g["cidr"] }], ip_protocol: @g["col"], from_port: @g["from"], to_port: @g["to"] }] })
      elsif @g["type"] == "ing"
        g.revoke_ingress({ ip_permissions: [{ user_id_group_pairs: [{ group_id: @g["cidr"] }], ip_protocol: @g["col"], from_port: @g["from"], to_port: @g["to"] }] })
      elsif @g["type"] == "eg"
        g.revoke_egress({ ip_permissions: [{ ip_ranges: [cidr_ip: @g["cidr"]], from_port: @g["from"], to_port: @g["to"], ip_protocol: @g["col"] }] })
      elsif @g["type"] == "eg6"
        g.revoke_egress({ ip_permissions: [{ ipv_6_ranges: [{ cidr_ipv_6: @g["cidr"] }], ip_protocol: @g["col"], from_port: @g["from"], to_port: @g["to"] }] })
      elsif @g["type"] == "egg"
        g.revoke_egress({ ip_permissions: [{ user_id_group_pairs: [{ group_id: @g["cidr"] }], ip_protocol: @g["col"], from_port: @g["from"], to_port: @g["to"] }] })
      end
    else
      if @g["type"] == "in"
        g.revoke_ingress({ cidr_ip: @g["cidr"], ip_protocol: @g["col"] })
      elsif @g["type"] == "in6"
        g.revoke_ingress({ ip_permissions: [{ ipv_6_ranges: [{ cidr_ipv_6: @g["cidr"] }], ip_protocol: @g["col"] }] })
      elsif @g["type"] == "ing"
        g.revoke_ingress({ ip_permissions: [{ user_id_group_pairs: [{ group_id: @g["cidr"] }], ip_protocol: @g["col"] }] })
      elsif @g["type"] == "eg"
        g.revoke_egress({ ip_permissions: [{ ip_ranges: [cidr_ip: @g["cidr"]], ip_protocol: @g["col"] }] })
      elsif @g["type"] == "eg6"
        g.revoke_egress({ ip_permissions: [{ ipv_6_ranges: [{ cidr_ipv_6: @g["cidr"] }], ip_protocol: @g["col"] }] })
      elsif @g["type"] == "egg"
        g.revoke_egress({ ip_permissions: [{ user_id_group_pairs: [{ group_id: @g["cidr"] }], ip_protocol: @g["col"] }] })
      end
    end
    redirect_to vpc_editSG_path(@g["sgid"])
  end

  # Add an IP address to a security group
  def addIP
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @g = params[:new]
    g = ec2.security_group(@g["gid"])
    if @g["type"] == "in"
      g.authorize_ingress({ ip_permissions: [{ ip_protocol: @g["protocol"], from_port: @g["fromPort"], to_port: @g["toPort"], ip_ranges: [{ cidr_ip: @g["cidr"], description: "custom" }] }] })
    elsif @g["type"] == "in6"
      g.authorize_ingress({ ip_permissions: [{ ipv_6_ranges: [{ cidr_ipv_6: @g["cidr"], description: "custom" }], ip_protocol: @g["protocol"], from_port: @g["fromPort"], to_port: @g["toPort"] }] })
    elsif @g["type"] == "ing"
      g.authorize_ingress({ ip_permissions: [{ user_id_group_pairs: [{ group_id: @g["cidr"], description: "custom" }], ip_protocol: @g["protocol"], from_port: @g["fromPort"], to_port: @g["toPort"] }] })
    elsif @g["type"] == "eg"
      g.authorize_egress({ ip_permissions: [{ ip_protocol: @g["protocol"], from_port: @g["fromPort"], to_port: @g["toPort"], ip_ranges: [{ cidr_ip: @g["cidr"], description: "custom" }] }] })
    elsif @g["type"] == "eg6"
      g.authorize_egress({ ip_permissions: [{ ipv_6_ranges: [{ cidr_ipv_6: @g["cidr"] }], ip_protocol: @g["protocol"], from_port: @g["fromPort"], to_port: @g["toPort"] }] })
    elsif @g["type"] == "egg"
      g.authorize_egress({ ip_permissions: [{ user_id_group_pairs: [{ group_id: @g["cidr"] }], ip_protocol: @g["protocol"], from_port: @g["fromPort"], to_port: @g["toPort"] }] })
    end
    redirect_to vpc_editSG_path(@g["gid"])
  end
end
