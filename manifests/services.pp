# Monitor basic services on our hosts.
class mon::services (
) {
  mon::icinga2::object::host { $trusted['certname']: }

  include mon::service::disk_all
  include mon::service::ping

  mon::service::i2 { 'icinga': }
  mon::service::i2 { 'load': }
  mon::service::i2 { 'procs': }
  mon::service::i2 { 'ssh': }
  mon::service::i2 { 'swap': }
  mon::service::i2 { 'users': }
}
