# Building and Running the container
**_Always verify that secrets.env is not pushed to the repo_**

Build the container
```bash
./build-container.sh
```

Create and fill the .env file
```bash
#Copy the template
cp secretsTemplate.env secrets.env

#Fill out the .env file using a file editor
gedit secrets.env
```

Start the Container
```bash
./start-container.sh
```

Then visit http://localhost:3000/


EVERYTHING BELOW I THINK IS HANDLED BY THE SETUP SCRIPTS BUT LEAVING HERE
FOR NOW.

cd project_name

bundle install
rails db:migrate RAILS_ENV=development      # Build the Database ( Create Tables )
rails db:seed                               # Seed the Database ( Admin Group, DEV ONLY: Admin User )
```

To view the webserver
```bash
bundle exec puma
```
