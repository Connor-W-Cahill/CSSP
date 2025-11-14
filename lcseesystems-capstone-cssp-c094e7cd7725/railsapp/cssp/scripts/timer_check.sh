#!/bin/bash

# Begin Whenever generated tasks for: /railsapp/cssp/config/schedule.rb at: 2020-06-11 14:50:29 +0000
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/snap/bin
cd /railsapp/cssp && bin/bundle exec rails runner -e development 'InstancesController.new.timer_check' >> log/cron_log.log 2>&1
# End Whenever generated tasks for: /railsapp/cssp/config/schedule.rb at: 2020-06-11 14:50:29 +0000
