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
  Variant[Integer,Pattern[/\A[0-9]+%\z/]] $wfree          = '10%',
  Variant[Integer,Pattern[/\A[0-9]+%\z/]] $cfree          = '20%',

  Optional[Enum['bytes', 'kB', 'MB', 'GB', 'TB']] $units  = undef,
  Integer[0,100] $inode_wfree                             = if $wfree =~ Pattern[/\A[0-9]+%\z/] { Integer($wfree.regsubst('%','')) } else { 20 },
  Integer[0,100] $inode_cfree                             = if $cfree =~ Pattern[/\A[0-9]+%\z/] { Integer($cfree.regsubst('%','')) } else { 10 },
) {
  $exclude_types_base = [
    'cgroup',
    'configfs',
    'debugfs',
    'devpts',
    'devtmpfs',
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

  mon::check::i2       { 'disk/disk all' :
    vars => {
      disk_all                 => true,
      disk_cfree               => $cfree,
      disk_wfree               => $wfree,
      disk_inode_cfree         => $inode_cfree,
      disk_inode_wfree         => $inode_wfree,

      disk_errors_only         => true,
      disk_exact_match         => true,
      disk_units               => $units,

      disk_exclude_type        => ($exclude_type + $exclude_types_base).unique(),
      disk_ignore_ereg_path    => $ignore_ereg_path,
      disk_ignore_eregi_path   => $ignore_eregi_path,
      disk_partitions_excluded => $partitions_excluded,
    }
  }
}
