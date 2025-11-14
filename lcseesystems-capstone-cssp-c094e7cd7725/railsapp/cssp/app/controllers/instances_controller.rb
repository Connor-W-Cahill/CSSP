class InstancesController < ApplicationController
  before_action :authenticate_user!
  before_action do
    redirect_to new_user_session_path unless current_user && !User2Group.where(user_id: current_user.id, group_id: 1).first.nil?
  end

  #Global Variable
  $INSTANCE_LENGTH = ENV["INSTANCE_LENGTH"].to_i

  def index
    @test = getInst
    @instance_max_time = $INSTANCE_LENGTH
    ec2 = Aws::EC2::Resource.new(region: ENV["REGION"])
    @AwsVPCs = getVPC
    @AMIList = getAMI
    @SubnetList = getSubnets
    @Vpc = ec2
    @ID = Array.new
    @Users = User.all
    @Groups = Group.all
    @instance_length = @test.size
    @user2_instance_maps = Instance2User.all
  end

  def show
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    @awsinstance = ec2.instance(params[:id])
    @user2_instance_maps = Instance2User.where(:instance_id => params[:id])
    @group2 = Instance2Group.where(:instance_id => params[:id])
    @secret2 = Secret2Ami.where(:ami_id => @awsinstance.image_id)
  end

  def start
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    @awsinstance = ec2.instance(params[:id])
    @awsinstance.start
    redirect_to action: "index"
  end

  def stop
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    @awsinstance = ec2.instance(params[:id])
    if @awsinstance.state.code == 16
      @awsinstance.stop
    end
    redirect_to action: "index"
  end

  def terminate
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    @awsinstance = ec2.instance(params[:id])
    allmaps = Instance2User.all
    allmaps.each do |map|
      #If instance listed in map matches instance to terminate
      if map.instance_id != nil && map.instance_id == @awsinstance.id
        #Find and destory mapping
        newmap = Instance2User.find(map.id)
        newmap.destroy
      end
    end
    allmaps = Instance2Group.all
    allmaps.each do |map|
      #If instance listed in map matches instance to terminate
      if map.instance_id != nil && map.instance_id == @awsinstance.id
        #Find and destory mapping
        newmap = Instance2Group.find(map.id)
        newmap.destroy
      end
    end
    @awsinstance.terminate
    redirect_to action: "index"
  end

  def terminateAll
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    ec2.vpcs({ filters: [{ name: "tag:Owner", values: ["cssp"] }, { name: "tag:tenantID", values: [ENV["TENANT_ID"]] }] }).each do |vpc|
      @awsinstances = ec2.instances({
        filters: [
          {
            name: "tag:Owner",
            values: ["cssp"],
          },
        ],
      })
      allmaps = Instance2User.all
      allgroups = Instance2Group.all
      @awsinstances.each do |awsInstance|
        allmaps.each do |map|
          #If instance listed in map matches instance to terminate
          if map.instance_id != nil && awsInstance.id == map.instance_id
            #Find and destory mapping
            newmap = Instance2User.find(map.id)
            newmap.destroy
          end
        end
        allgroups.each do |map|
          #If instance listed in map matches instance to terminate
          if map.instance_id != nil && map.instance_id == awsInstance.id
            #Find and destory mapping
            newmap = Instance2Group.find(map.id)
            newmap.destroy
          end
        end
        awsInstance.terminate
      end
    end

    redirect_to action: "index"
  end

  def stopAll
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    ec2.vpcs({ filters: [{ name: "tag:Owner", values: ["cssp"] }] }).each do |vpc|
      @awsinstances = ec2.instances({
        filters: [
          {
            name: "tag:Owner",
            values: ["cssp"],
          },
        ],
      })
      @awsinstances.each do |awsInstance|
        if awsInstance.state.code == 16
          awsInstance.stop
        end
      end
    end
    redirect_to action: "index"
  end

  def startAll
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    ec2.vpcs({ filters: [{ name: "tag:Owner", values: ["cssp"] }] }).each do |vpc|
      @awsinstances = ec2.instances({
        filters: [
          {
            name: "tag:Owner",
            values: ["cssp"],
          },
        ],
      })
      @awsinstances.each do |awsInstance|
        if awsInstance.state.code == 80
          awsInstance.start
        end
      end
    end
    redirect_to action: "index"
  end

  def add
    ec2 = Aws::EC2::Resource.new(:region => REGION)
    @amiType = params[:amiType]
    if params[:instanceAssociation].eql? "None"
      @association = ec2.security_groups({ filters: [{ name: "group-name", values: ["default"] }, { name: "vpc-id", values: [ec2.subnet(params[:subnetAssociation]).vpc_id] }] }).first.id
    else
      @associateEmail = params[:instanceAssociation]
      if ec2.security_groups({ filters: [{ name: "group-name", values: [@associateEmail] }, { name: "vpc-id", values: [ec2.subnet(params[:subnetAssociation]).vpc_id] }] }).first != nil
        @association = ec2.security_groups({ filters: [{ name: "group-name", values: [@associateEmail] }, { name: "vpc-id", values: [ec2.subnet(params[:subnetAssociation]).vpc_id] }] }).first.id
      else
        @association = ec2.create_security_group({
          group_name: @associateEmail,
          description: "Security group for " + @associateEmail,
          vpc_id: ec2.subnet(params[:subnetAssociation]).vpc_id,
        })

        @sg_association = ec2.security_groups({ filters: [{ name: "group-name", values: ["Internal"] }, { name: "vpc-id", values: [ec2.subnet(params[:subnetAssociation]).vpc_id] }] }).first.id

        @association.create_tags(tags: [{ key: "Owner", value: "cssp" }])
        instance = ec2.create_instances({
          image_id: params[:selectedAMI],
          subnet_id: params[:subnetAssociation],
          instance_type: params[:amiType],
          user_data: "csspserver",
          security_group_ids: [@association.id, @sg_association],
          min_count: "1",
          max_count: "1",
        })

        instance.batch_create_tags({
          tags: [
            { key: "Owner", value: "cssp" },
            { key: "Description", value: params[:instname] },
            { key: "Name", value: "csspinstance" },
            { key: "tenantID", value: ENV["TENANT_ID"] },
          ],
        })
        @instID = instance.first().id

        if @associateEmail != nil
          @user2_instance_map = Instance2User.create(:user_email => @associateEmail, :instance_id => @instID)
        else
          redirect_to instances_path
        end
        return
      end
    end

    @sg_association = ec2.security_groups({ filters: [{ name: "group-name", values: ["Internal"] }, { name: "vpc-id", values: [ec2.subnet(params[:subnetAssociation]).vpc_id] }] }).first.id

    instance = ec2.create_instances({
      image_id: params[:selectedAMI],
      subnet_id: params[:subnetAssociation],
      instance_type: params[:amiType],
      user_data: "csspserver",
      security_group_ids: [@association, @sg_association],
      min_count: "1",
      max_count: "1",
    })
    instance.batch_create_tags({
      tags: [
        { key: "Owner", value: "cssp" },
        { key: "Description", value: params[:instname] },
        { key: "Name", value: "csspinstance" },
        { key: "tenantID", value: ENV["TENANT_ID"] },
      ],
    })
    @instanceID = instance.first.id
    if @associateEmail != nil
      @user2_instance_map = Instance2User.create(:user_email => @associateEmail, :instance_id => @instanceID)
    end
    if params[:redirect] == nil
      redirect_to instances_url
    end
  end

  def addGroupInstances
    group = params[:gid]
    gid = Group.where(:name => group).first.id
    User2Group.where(:group_id => gid).each do |assoc|
      uid = assoc.user_id
      user = User.where(:id => uid).first
      email = user.email
      self.params = { :instname => params[:instname], :amiType => params[:amiType], :subnetAssociation => params[:subnetAssociation], :selectedAMI => params[:selectedAMI], :instanceAssociation => email, :redirect => "NO" }
      add
    end
    redirect_to instances_path
  end

  def new
    ami = params[:ami]
  end

  def edit
    @instance = Instance.find(params[:id])
  end

  def update
    @instance = Instance.find(params[:id])

    if @instance.update(instance_params)
      redirect_to @instance
    else
      render "edit"
    end
  end

  def destroy
    @instance = Instance.find(params[:id])
    @instance.destroy

    redirect_to @instance
  end

  #*****************************************
  def timer_check
    #Get a list of all the cssp instances
    ec2 = Aws::EC2::Resource.new()
    @instances = ec2.instances(filters: [{ name: "tag:Owner", values: ["cssp"] }])

    #For each instance in the list of instances
    @instances.each do |inst|

      #Check if the current instance is running, we only want to stop running instances
      if inst.state.name == "running"

        #Get the time the instance was launch
        puts("Instance launch time:")
        inst_time = inst.launch_time
        print(inst_time)
        print("\n")

        #Get the current time
        puts("Current time:")
        curr_time = Time.now
        print(curr_time)
        print("\n")

        inst_total_sec = inst_time.hour * 3600 + inst_time.min * 60 + inst_time.sec

        curr_total_sec = curr_time.hour * 3600 + curr_time.min * 60 + curr_time.sec

        #Compare the total seconds at the current time and the instance launch time to get the total hours the instance has been running
        puts("Elapsed time from when instance #{inst.id} was last launched to now:")
        time_elapsed_min = (curr_time - inst_time) / 60
        print(time_elapsed_min)
        print("\n")

        #If the up-time of the instance surpases the length of the alloted time.
        #Side note: whenever/cron run on set intervals to check this case, hence the >= and not ==
        if time_elapsed_min >= $INSTANCE_LENGTH #Local instance timer should be a tag value for timer extensions

          #Stop the instance and log it
          inst.stop
          puts("Instance #{inst.id} was stopped")
        end
      end
    end
  end

  def extend_timer
  end

  #*****************************************

  private

  def instance_params
    params.require(:instance).permit(:aws_instance)
  end
end
