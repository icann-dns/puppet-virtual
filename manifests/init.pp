# @summary 
#   class to install tools for virtual guests, specificly on vmware
class virtual {
  if $::is_virtual {
    if $::kernel == 'Linux' {
      ensure_packages(['haveged'])
      service { 'haveged':
        ensure    => running,
        enable    => true,
        require   => Package['haveged'],
        subscribe => Package['haveged'],
      }
    }
    if $::virtual == 'vmware' {
      include virtual::vmware
    }
  }
}
