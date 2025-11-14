class AccountsController < ApplicationController
  before_action :set_account, only: [:show, :edit, :update, :destroy]

  skip_before_action :authenticate_user!, only: [:create], raise: false
  before_action do
    redirect_to new_user_session_path unless current_user && !User2Group.where(user_id: current_user.id, group_id: 1).first.nil?
  end

  respond_to :html

  def index
    @users = User.all
    respond_with(@users)
  end

  def create
    if params[:adduser] != nil
      user = params[:adduser]
      @user = User.create(email: user["email"], password: user["password"], provider: "google_oauth2", current_sign_in_ip: "127.0.0.1")
      @user.save
    elsif params[:addusers] != nil
      users = params[:addusers]
      usersarr = users["email"].split(",")

      usersarr.each do |user|
        user = user.strip
        @user = User.create(email: user, password: users["password"], provider: "google_oauth2", current_sign_in_ip: "127.0.0.1")
        @user.save
      end
    else
      #Implement error catch later, redirect for now
      redirect_to accounts_path, turbolinks: false
    end

    redirect_to accounts_path, turbolinks: false
  end

  def show
    @user = User.find(params[:id])

    # All groups where the Users is a member
    @groups = Group.joins(
      "LEFT JOIN user2_groups ON user2_groups.group_id = groups.id AND user2_groups.user_id = #{params[:id]}"
    ).where("user2_groups.id IS NOT NULL")

    #All Secrets Associated with the User
    # SELECT secret2_users.id, secrets.secret_name
    # FROM secret2_users
    # JOIN secrets ON
    # secret2_users.secret_id = secrets.id AND
    # secret2_users.user_id = 1;
    @secrets2user = Secret2User.select(
      "secret2_users.id, secrets.secret_name"
    ).joins(
      "JOIN secrets ON secret2_users.secret_id = secrets.id AND secret2_users.user_id = #{params[:id]}"
    )

    # All Instances associated with the User
    @instances2user = Instance2User.where(user_email: @user.email)

    respond_with(@user)
  end

  def edit
    # Information from Users Table
    @user = User.find(params[:id])
    # All groups where the Users is a member
    @groups = Group.joins("LEFT JOIN user2_groups ON user2_groups.group_id = groups.id AND user2_groups.user_id = #{params[:id]}").where("user2_groups.id IS NOT NULL")
    # All groups where the User is not a member
    @nongroups = Group.joins("LEFT JOIN user2_groups ON user2_groups.group_id = groups.id AND user2_groups.user_id = #{params[:id]}").where("user2_groups.id IS NULL")
  end

  def destroy
    @user = User.find(params[:id])
    if @user.id != 1 && Instance2User.where(user_email: @user.email).first.nil? && User2Group.where(user_id: @user.id).first.nil?
      @user.destroy
    end
    redirect_to accounts_path
  end

  private

  def set_account
    @user = User.find_by(params[:email])
  end
end
