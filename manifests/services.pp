# Monitor basic services on our hosts.
class mon::services (
) {
  mon::icinga2::object::host { $trusted['certname']: }

  mon::icinga2::object::service { 'icinga': }

  #mon::icinga2::object::service { 'ping4': }

  include mon::service::disk_all
  include mon::service::i2::load
  include mon::service::i2::ping6
  include mon::service::i2::procs
  include mon::service::i2::ssh
  include mon::service::i2::swap
  include mon::service::i2::users
}
