# Use this file to easily define all of your cron jobs.
#
# It's helpful, but not entirely necessary to understand cron before proceeding.
# http://en.wikipedia.org/wiki/Cron

# Example:
#
# set :output, "/path/to/my/cron_log.log"
#
# every 2.hours do
#   command "/usr/bin/some_great_command"
#   runner "MyModel.some_method"
#   rake "some:great:rake:task"
# end
#
# every 4.days do
#   runner "AnotherModel.prune_old_records"
# end

set :output, "log/cron_log.log"
set :bundle_command, "bundle exec"
#Share Environment
ENV.each { |k, v|
  env(k, v) unless
    [
    "HOSTNAME", "PWD", "HOME", "LS_COLORS", "TERM", "SHLVL", "OLDPWD",
    "CSSP_ADMIN_EMAIL", "CSSP_ADMIN_PASSWORD",
    "AWS_ACCESS_KEY_ID", "AWS_SECRET_ACCESS_KEY", "REGION", "TENANT_ID",
    "GOOGLE_CLIENT_ID", "GOOGLE_SECRET",
  ].include?(k)
}

every 1.minutes do
  runner "InstancesController.new.timer_check"
end
