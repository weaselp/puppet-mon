# Configure icinga2 server
class mon::icinga2::master (
) {
  assert_private()
  if ! defined(Class['mon']) {
    fail('You must include the mon base class first.')
  }

  class{'mon::icinga2::master::icinga2': }
  class{'mon::icinga2::master::icingaweb2':
    ido_db_password        => $mon::icinga2_ido_db_password,
    icingaweb_api_password => $mon::icinga2_icingaweb_api_password,
  }

  #$hosts = puppetdb_query(
  #'resources {
  #   type = "Icinga2::Object::Host" and
  #   tag = "mon::icinga2::object::host" and
  #   exported = true
  # }')
  $hosts = puppetdb_query(
    [ 'from',
      'resources',
      [ 'and',
        ['=', 'type', 'Icinga2::Object::Host'],
        ['=', 'tag', 'mon::icinga2::object::host'],
        ['=', 'exported', true],
      ],
      ['order_by', ['certname']],
    ])
  $services = puppetdb_query(
    [ 'from',
      'resources',
      [ 'and',
        ['=', 'type', 'Icinga2::Object::Service'],
        ['=', 'tag', 'mon::icinga2::object::service'],
        ['=', 'exported', true],
      ],
      ['order_by', ['certname', 'title']]
    ])
  $icinga_conf = @(EOF)
    <%- |
      Array[Hash] $hosts,
      Array[Hash] $services,
    | -%>

    <%- $hosts.each |$item| { -%>
    # <%= $item['type'] %>[<%= $item['title'] %>]
    object Host "<%= $item['title'] %>" {
    <%-   pick($item['imports'], []).each |$import| { -%>
      import "<%= $i %>"
    <%- } -%>
    <%-   $parameters = $item['parameters'].filter |$key, $val| { !($key in ['tag', 'target', 'require', 'service_name', 'import']) } -%>
    <%=   icinga2_attributes($parameters, 2) -%>
    }
    <%- } -%>


    <%- $services.each |$item| { -%>
    # <%= $item['type'] %>[<%= $item['title'] %>]
    object Service "<%= $item['parameters']['service_name'] %>" {
    <%-   pick($item['imports'], []).each |$import| { -%>
      import "<%= $i %>"
    <%- } -%>
    <%-   $parameters = $item['parameters'].filter |$key, $val| { !($key in ['tag', 'target', 'require', 'service_name', 'import']) } -%>
    <%=   icinga2_attributes($parameters, 2) -%>
    }
    <%- } -%>
    | EOF
  file { '/etc/icinga2/zones.d/master/puppet.conf':
    tag     => 'icinga2::config::file',
    content => inline_epp($icinga_conf, {
      hosts    => $hosts,
      services => $services,
    }),
  }
  concat { '/etc/icinga2/zones.d/master/auto-puppet.conf':
    tag            => 'icinga2::config::file',
    owner          => 'root',
    group          => $icinga2::globals::group,
    mode           => '0440',
    warn           => true,
    ensure_newline => true,
  }
  Concat::Fragment <<| tag == 'mon::icinga2::object' |>> {
    target => '/etc/icinga2/zones.d/master/auto-puppet.conf',
  }
  #Icinga2::Object::Host    <<| tag == 'mon::icinga2::object::host'    |>>
  #Icinga2::Object::Service <<| tag == 'mon::icinga2::object::service' |>>

  file { [
    '/etc/icinga2/zones.d/master',
    '/etc/icinga2/zones.d/global-templates',
    ]:
    ensure  => directory,
    owner   => 'root',
    group   => 'root',
    mode    => '0755',
    force   => true,
    recurse => true,
    purge   => true,
  }
}
