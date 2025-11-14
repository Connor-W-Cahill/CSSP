#!/bin/bash

(echo "${AWS_ACCESS_KEY_ID}" && echo "${AWS_SECRET_ACCESS_KEY}" && echo "${REGION}" && echo) | aws configure

whenever --update-crontab --set environment=production

service cron restart
service cron status

export SECRET_KEY_BASE=$SECRET_KEY_BASE

if [ ! -f "db/production.sqlite3" ]; then
    RAILS_ENV=production rails db:create db:migrate db:seed
fi

rails assets:clobber
rails assets:precompile

#Run in production without ssl
#RAILS_SERVE_STATIC_FILES=true RAILS_ENV=production bundle exec puma

#Run in production with ssl
RAILS_SERVE_STATIC_FILES=true RAILS_ENV=production bundle exec puma -b 'ssl://0.0.0.0:443?key=server.key&cert=server.crt' -b 'tcp://0.0.0.0:80'

