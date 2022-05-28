# Install a check script on a host
#
# The check name is given by check_command, which defaults to the resource title.
#
# If a class by that name exists in any of the mon::checkcommand_classname_prefixes,
# then we include that class.  Otherwise, we try to install the file in
# $mon::monitoring_home/bin/ from the sources in mon::checkcommand_sources.
#
# @param check_command
#   Icinga check command for this service
define mon::install_checkcommand (
  Pattern[/\A[a-zA-Z0-9_]+\z/] $check_command = $title,
) {
  if ! defined(Class['mon']) {
    fail('You must include the mon base class first.')
  }

  $potential_class_names = $mon::checkcommand_classname_prefixes.map |$prefix| {
    "${prefix}::${check_command}"
  }
  $defined_class_names = $potential_class_names.filter |$cn| { defined($cn) }
  unless $defined_class_names.empty() {
    include $defined_class_names[0]
  } else {
    $potential_source_names = $mon::checkcommand_sources.map |$prefix| {
      "${prefix}/${check_command}"
    }
    file { "${mon::monitoring_home}/bin/${check_command}":
      mode   => '0555',
      owner  => 'root',
      group  => 'root',
      source => $potential_source_names,
    }
  }
}
