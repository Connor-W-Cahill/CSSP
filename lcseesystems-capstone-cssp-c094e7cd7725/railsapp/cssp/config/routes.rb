Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  # root "articles#index"

  # Authentication
  devise_for :users, controllers: {
                       omniauth_callbacks: "users/omniauth_callbacks",
                       sessions: "users/sessions",
                       registrations: "users/registrations",
                     }

  # Welcome Page
  get "welcome/bootstrap"
  root "welcome#index"

  # Secret Management
  post "secrets/delAssocUser"
  post "secrets/delAssocAMI"
  post "secrets/delAssocGroup"
  post "secrets/updateAssocUser"
  post "secrets/updateAssocGroup"
  post "secrets/updateAssocAMI"
  post "secrets/associate"
  resources :secrets, only: [:index, :create, :edit, :update, :destroy]

  # Group Management
  delete "groups/:id", to: "groups#deletegroup", as: "group"
  post "groups/createuser2group"
  post "groups/deleteuser2group"
  resources :groups, only: [:index, :create, :show, :edit, :update]

  # Account Management
  resources :accounts, only: [:index, :create, :show, :edit, :update, :destroy]

  #VPC Management
  post "vpc/newVPC"
  post "vpc/createSubnet"
  post "vpc/createSubnetAutoNet"
  post "vpc/newSG"
  get "vpc/:netid/editNet", to: "vpc#editNet", as: "vpc_editNet"
  get "vpc/:sgid/editSG", to: "vpc#editSG", as: "vpc_editSG"
  delete "vpc/deleteSG"
  delete "vpc/deleteSubnet"
  post "vpc/addRule"
  post "vpc/delRule"
  post "vpc/addIP"
  resources :vpc, only: [:index, :show, :destroy]

  # Associate Instances
  post "instance_maps/associate"
  post "instance_maps/create"
  post "instance_maps/update"
  delete "instance_maps/destroyInstance2"
  resources :instance_maps, only: [:index, :edit, :destroy]

  # Instance Management
  post "instances/startAll"
  post "instances/stopAll"
  post "instances/terminateAll"
  post "instances/start"
  post "instances/stop"
  post "instances/terminate"
  delete "instances/delassoc"
  delete "instances/delGassoc"
  resources :instances, only: [:index, :show]

  # User Instances
  post "user_instances/start"
  post "user_instances/stop"
  post "user_instances/reset"
  post "user_instances/extend"
  resources :user_instances, only: [:index, :show]

  #AMI Management
  get "ami/temp"
  get "ami/newInstance"
  get "ami/instanceFromAMI"
  post "ami/createInstanceFromAMI"
  post "ami/updateImage"
  post "ami/newUser"
  post "ami/newGroup"
  post "ami/createImage"
  post "ami/setGlobalTimer"
  resources :ami, only: [:index, :destroy, :edit]
end
