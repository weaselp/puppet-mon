# Monitor basic services on our hosts.
class mon::services (
) {
  mon::icinga2::object::host { $trusted['certname']: }

  mon::icinga2::object::service { 'icinga': }

  include mon::service::disk_all
  include mon::service::ping

  mon::check::i2 { 'load': }
  mon::check::i2 { 'procs': }
  mon::check::i2 { 'ssh': }
  mon::check::i2 { 'swap': }
  mon::check::i2 { 'users': }
}
