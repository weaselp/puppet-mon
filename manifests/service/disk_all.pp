# Check all filesystems
#
# Auto-ignore filesystems from mon::check::disk.
#
# @param wfree
#   Exit with WARNING status if less than INTEGER units of disk are free or Exit with WARNING status if less than PERCENT of disk space is free
# @param cfree
#   Exit with CRITICAL status if less than INTEGER units of disk are free or Exit with CRITCAL status if less than PERCENT of disk space is free
#
# @param inode_cfree
#   Exit with CRITICAL status if less than PERCENT of inode space is free
# @param inode_wfree
#   Exit with WARNING status if less than PERCENT of inode space is free
#
# @param units
#   Choose bytes, kB, MB, GB, TB (default: MB)
class mon::service::disk_all (
  Variant[Integer,Pattern[/\A[0-9]+%\z/]] $wfree                        = '10%',
  Variant[Integer,Pattern[/\A[0-9]+%\z/]] $cfree                        = '20%',

  Optional[Enum['bytes', 'kB', 'MB', 'GB', 'TB']] $units                          = undef,
  Optional[Integer[0,100]] $inode_wfree                                           = if $wfree =~ Pattern[/\A[0-9]+%\z/] { Integer($wfree.regsubst('%','')) } else { 20 },
  Optional[Integer[0,100]] $inode_cfree                                           = if $cfree =~ Pattern[/\A[0-9]+%\z/] { Integer($cfree.regsubst('%','')) } else { 10 },
) {
  $exclude_types_base = [
    'cgroup',
    'configfs',
    'debugfs',
    'devpts',
    'hugetlbfs',
    'overlay',
    'proc',
    'shm',
    'sysfs',
    'tracefs',
    'udev',
  ]

  $exclude_type        = pick($facts.dig('mon', 'misc', 'disk_all', 'ignore', 'type'), [])
  $ignore_ereg_path    = pick($facts.dig('mon', 'misc', 'disk_all', 'ignore', 'ereg_path'), [])
  $ignore_eregi_path   = pick($facts.dig('mon', 'misc', 'disk_all', 'ignore', 'eregi_path'), [])
  $partitions_excluded = pick($facts.dig('mon', 'misc', 'disk_all', 'ignore', 'partitions'), [])

  mon::check::i2::disk { 'mon::service::disk_all' :
    service_name        => 'disk all',

    cfree               => $cfree,
    wfree               => $wfree,
    inode_cfree         => $inode_cfree,
    inode_wfree         => $inode_wfree,

    errors_only         => true,
    exact_match         => true,
    units               => $units,

    exclude_type        => ($exclude_type + $exclude_types_base).unique(),
    ignore_ereg_path    => $ignore_ereg_path,
    ignore_eregi_path   => $ignore_eregi_path,
    partitions_excluded => $partitions_excluded,
  }
}
