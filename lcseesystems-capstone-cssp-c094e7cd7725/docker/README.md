# DOCKER

CSSP requires installing docker as it is a dockerized ruby on rails web application. 

The following installation guide should cover Ubuntu.

## Installating Docker

```bash
apt install docker.io
```

## Post-Installation

After installing docker add your user to the docker group

```bash
usermod -aG docker $USER
```
Then refresh the groups permissions
```
newgrp docker
```

Make sure the user is in the docker group. It should appear when you type groups. For example:
```bash
kro@krodesktop:~$ groups

kro adm cdrom sudo dip plugdev lxd docker
```
If your user is in the docker group then you can manage all docker
containers without needing to use sudo or root.

## About the Containers

The three subdirectories [*cssp-dev* and *cssp-prod*] each contain a docker container that performs seperate actions.

+ **cssp-dev** - Development Container direct to Rails server
+ **cssp-prod** - Production Container with HTTP redirect through Apache

The development server is volume mounted to the host operating system and allows for on the fly changes to the code with automatic viewing

The production server take the files as they exist now and place them into the docker container. Any changes to the code requires the container to be rebuilt.

## Building the Containers
**FROM WITHIN A SUBDIRECTORY**

Build the container
```bash
./buildcontainer.sh
```
Create secrets environment file
```bash
cp secretsTemplate.env secrets.env
```
Fill out the secrets.env
```bash
# Default Admin Email for account that will be added to Admin group
CSSP_ADMIN_EMAIL=

# Length of time in hours that AWS EC2 instances should stay active
#   i.e. INSTANCE_LENGTH=0.167 - Instances live for 10 minutes
#   i.e. INSTANCE_LENGTH=8     - Instnaces live for 8 hours
INSTANCE_LENGTH=

# AWS API Access Keys 
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=

# AWS Region Where AMIs/Instances Live that matches AWS Access keys
#   i.e. us-east-1, us-east-2, us-west-1, us-west-2
#   https://docs.aws.amazon.com/general/latest/gr/ec2-service.html
REGION=

# Value used to differentiate CSSP data in AWS
TENANT_ID=

# Google API Keys for OAuth2
GOOGLE_CLIENT_ID=
GOOGLE_SECRET=
```
Start the container
```bash
./start-container.sh
```
The production container will automaticaly configure the environment and start the server
For the development container do the following commands
```bash
./setup-dev.sh
./start-puma-dev.sh
```