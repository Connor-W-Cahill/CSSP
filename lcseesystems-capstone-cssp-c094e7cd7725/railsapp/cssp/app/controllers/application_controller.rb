class ApplicationController < ActionController::Base
  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception
  ## Implement devise
  before_action :authenticate_user!
  REGION = ENV["REGION"]

  def getVPC
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    ret = []
    ec2.vpcs({ filters: [{ name: "tag:Owner", values: ["cssp"] }] }).each do |vpc|
      tenancy = true
      vpc.tags.each do |tag|
        if tag.key == "tenantID"
          if tag.value == ENV["TENANT_ID"]
            tenancy = true
            break
          end
          tenancy = false
          break
        end
      end
      if tenancy == true
        ret.append(vpc)
      end
    end
    return ret
  end

  def getSubnets
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    ret = []
    ec2.subnets({ filters: [{ name: "tag:Owner", values: ["cssp"] }] }).each do |vpc|
      tenancy = true
      vpc.tags.each do |tag|
        if tag.key == "tenantID"
          if tag.value == ENV["TENANT_ID"]
            tenancy = true
            break
          end
          tenancy = false
          break
        end
      end
      if tenancy == true
        ret.append(vpc)
      end
    end
    return ret
  end

  def getOutboundSG
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    ec2.security_groups({ filters: [{ name: "tag:Owner", values: ["cssp"] }, { name: "group-name", values: ["default"] }] }).first.id
  end

  #
  def getAMI
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    ret = []
    ec2.images({ filters: [{ name: "tag:Owner", values: ["cssp"] }] }).each do |vpc|
      tenancy = true
      vpc.tags.each do |tag|
        if tag.key == "tenantID"
          if tag.value == ENV["TENANT_ID"]
            tenancy = true
            break
          end
          tenancy = false
          break
        end
      end
      if tenancy == true
        ret.append(vpc)
      end
    end
    return ret
  end

  def getInst
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    ret = []
    ec2.instances({ filters: [{ name: "tag:Owner", values: ["cssp"] }] }).each do |vpc|
      tenancy = true
      vpc.tags.each do |tag|
        if tag.key == "tenantID"
          if tag.value == ENV["TENANT_ID"]
            tenancy = true
            break
          end
          tenancy = false
          break
        end
      end
      if tenancy == true
        if vpc.state.name != "terminated"
          ret.append(vpc)
        end
      end
    end
    return ret
  end
end
