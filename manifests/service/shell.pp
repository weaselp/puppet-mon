# Call a check command via a shell
#
# @param service_name
#   Name of this icinga2 service
# @param display_name
#   A short description of this service
#
# @param command
#   Shell command to call
# @param sudo
#   Run shell command as root or as the given user
#
# @param check_interval  cf. icinga2::object::service
# @param retry_interval  cf. icinga2::object::service
define mon::service::shell (
  Pattern[/\A\//] $command,
  String $service_name           = $title,

  Optional[String] $display_name = undef,
  Variant[Boolean,Pattern[/\A[a-z0-9_-]+\z/]] $sudo = false,

  Optional[Icinga2::Interval] $check_interval = undef,
  Optional[Icinga2::Interval] $retry_interval = undef,
) {
  if $sudo =~ String {
    $prefix_sudo = "sudo -u '${sudo}'"
    $sudo_user = $sudo
  } elsif $sudo {
    $prefix_sudo = 'sudo'
    $sudo_user = 'root'
  } else {
    $prefix_sudo = undef
  }

  if $sudo_user {
    sudo::conf { "icinga-shell-${title}":
      content => "nagios ALL=(${sudo_user}) NOPASSWD: ${command}",
    }
  }

  $_command = [
    $prefix_sudo,
    $command,
  ].delete_undef_values().join(' ')
  mon::service { "shell/${title}" :
    service_name   => $service_name,
    display_name   => $display_name,
    vars           => {
      command => $_command,
    },
    check_interval => $check_interval,
    retry_interval => $retry_interval,
  }
}
