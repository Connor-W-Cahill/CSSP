class SecretsController < ApplicationController
  before_action :authenticate_user!
  before_action do
    redirect_to new_user_session_path unless current_user && !User2Group.where(user_id: current_user.id, group_id: 1).first.nil?
  end

  def index
    #Used in Create Secret Modal
    @secret = Secret.new
    @amis = getAMI
    @users = User.all
    @groups = Group.all

    #List of All Secrets
    @secrets = Secret.all

    # Secrets and Associated Usrs
    #SELECT secret2_users.user_id, users.email, secret2_users.secret_id, secrets.secret_name, secret2_users.instructions
    #FROM secret2_users
    #LEFT JOIN secrets ON secret2_users.secret_id = secrets.id
    #LEFT JOIN users ON secret2_users.user_id = users.id
    @secret2users = Secret2User.select(
      "secret2_users.id, secret2_users.user_id, users.email, secret2_users.secret_id, secrets.secret_name, secret2_users.instructions"
    ).joins(
      "LEFT JOIN secrets ON secret2_users.secret_id = secrets.id LEFT JOIN users ON secret2_users.user_id = users.id"
    )

    # Secrets and Associated Groups
    #SELECT secret2_groups.group_id, groups.name, secret2_groups.secret_id, secrets.secret_name, secret2_groups.instructions
    #FROM secret2_groups
    #LEFT JOIN secrets ON secret2_groups.secret_id = secrets.id
    #LEFT JOIN groups ON secret2_groups.group_id = groups.id
    @secret2groups = Secret2Group.select(
      "secret2_groups.id, secret2_groups.group_id, groups.name, secret2_groups.secret_id, secrets.secret_name, secret2_groups.instructions"
    ).joins(
      "LEFT JOIN secrets ON secret2_groups.secret_id = secrets.id LEFT JOIN groups ON secret2_groups.group_id = groups.id"
    )

    # Secrets and AMI IDs
    @secret2amis = Secret2Ami.all
  end

  def create
    val = params[:new]

    @secret = Secret.create(secret_params)
    redirect_to action: "index"
  end

  def edit
    @secret = Secret.find(params[:id])
  end

  def update
    secret = Secret.find(params[:id])
    secret.update(secret_params)
    redirect_to action: "index"
  end

  def destroy
    secret = Secret.find(params[:id])

    # Destroy Associations with Users
    Secret2User.where(:secret_id => params[:id]).each do |assoc|
      assoc.destroy
    end
    # Destroy Associations with AMIs
    Secret2Ami.where(:secret_id => params[:id]).each do |assoc|
      assoc.destroy
    end
    # Destroy Associations with Groups
    Secret2Group.where(:secret_id => params[:id]).each do |assoc|
      assoc.destroy
    end

    secret.destroy

    redirect_to action: "index"
  end

  def associate
    val = params[:new]

    if val["assoc"] == "user"
      # Create Association with User
      secret2_user = Secret2User.create(user_id: val["user"], secret_id: val["sid"], instructions: val["instruction"])
    elsif val["assoc"] == "ami"
      # Create Association with AMI
      ami2_secret = Secret2Ami.create(ami_id: val["ami"], secret_id: val["sid"], instructions: val["instruction"])
    elsif val["assoc"] == "group"
      # Create Association with Group
      secret2_group = Secret2Group.create(group_id: val["group"], secret_id: val["sid"], instructions: val["instruction"])
    end

    redirect_to action: "index"
  end

  def updateAssocUser
    val = params[:assoc]
    assoc = Secret2User.find(val["id"])
    assoc.update(secret2_user_params)
    redirect_to action: "index"
  end

  def updateAssocGroup
    val = params[:assoc]
    assoc = Secret2Group.find(val["id"])
    assoc.update(secret2_group_params)
    redirect_to action: "index"
  end

  def updateAssocAMI
    val = params[:assoc]
    assoc = Secret2Ami.find(val["id"])
    assoc.update(secret2_ami_params)
    redirect_to action: "index"
  end

  def delAssocUser
    assoc = Secret2User.find(params[:id])
    assoc.destroy
    redirect_to request.path
  end

  def delAssocGroup
    assoc = Secret2Group.find(params[:id])
    assoc.destroy
    redirect_to action: "index"
  end

  def delAssocAMI
    assoc = Secret2Ami.find(params[:id])
    assoc.destroy
    redirect_to action: "index"
  end

  private

  def secret_params
    params.require(:secret).permit(:secret_name, :secret_data, :secret_description)
  end

  def secret2_user_params
    params.require(:assoc).permit(:id, :user_id, :secret_id, :instructions)
  end

  def secret2_ami_params
    params.require(:assoc).permit(:id, :ami_id, :secret_id, :instructions)
  end

  def secret2_group_params
    params.require(:assoc).permit(:id, :group_id, :secret_id, :instructions)
  end
end
