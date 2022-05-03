# Configure icinga2 server
#
class mon::icinga2::master::icinga2 (
) {
  assert_private()
  assert_type(Boolean, $mon::icinga2::is_master)

  class { 'icinga2':
    constants => {
      'ZoneName'   => 'master',
      'TicketSalt' => $mon::icinga2::ssl_ticket_salt,
    },
  }
  include icinga2::pki::ca

  class { 'icinga2::feature::api':
    pki             => 'none',
    accept_commands => true,
    bind_host       => '::',
    endpoints       => {},
    zones           => {},
  }
}
