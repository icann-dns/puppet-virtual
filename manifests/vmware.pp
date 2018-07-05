# @summary 
#   class to install tools for vmware
#
# @param packages
#   Array of packages to install
# @param services
#   Array of services to manage
# @param tool_box_cmd
#   path to tool box command
#
class virtual::vmware (
  Array[String]        $packages,
  Array[String]        $services,
  Stdlib::Absolutepath $tool_box_cmd,
) {
  ensure_packages($packages)
  service { $services:
    #ensure   => running,
    enable  => true,
    require =>  Package[$packages],
  }
  exec { 'disable_time_sync':
    command => "${tool_box_cmd} timesync disable \
    && ntpdate -s time.nist.gov",
    onlyif  => "${tool_box_cmd} timesync status | grep Enabled",
    require => Package[$packages],
  }
}
