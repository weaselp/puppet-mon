# Add icingadb to an icinga primary system
#
# @param icinga2_icingadb_db_password
#   DB Password for the icingadb database user
# @param icinga2_icingadb_web_api_password
#   Password for icingadbweb's API access.
# @param icingadb_web
#   Also configure the icinga-db-web module
class mon::icinga2::master::icingadb (
  String $icinga2_icingadb_db_password = undef,
  String $icinga2_icingadb_web_api_password = undef,
  Boolean $icingadb_web = true,
) {
  $pg_dbname = 'icingadb'
  $pg_username = 'icingadb'
  $pg_password = $icinga2_icingadb_db_password

  ensure_packages([
      'icingadb',
      'redis-server',
  ])

  #####
  ##### icingadb
  #################################################
  file { '/etc/icingadb':
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  postgresql::server::db { $pg_dbname:
    user     => $pg_username,
    owner    => $pg_username,
    password => postgresql::postgresql_password($pg_username, $pg_password),
  }
  -> postgresql::server::extension { 'citext':
    database => $pg_dbname,
  }
  $initdb_dependencies = [Postgresql::Server::Extension['citext']]

  exec { 'icingadb-initdb':
    path        => $facts['path'],
    user        => 'root',
    provider    => 'shell',
    # lint:ignore:strict_indent
    command     => @("EOF"),
      su --whitelist-environment PGPASSWORD - postgres bash -c 'psql \
        --host=localhost \
        --dbname=${pg_dbname} \
        --username=${pg_username} \
        --file=/usr/share/icingadb/schema/pgsql/schema.sql' &&
        touch /etc/icingadb/.puppet-dbinit-done ||
        (echo 'CreateDB failed' >&2; rm -f /etc/icingadb/.puppet-dbinit-done; false)
      EOF
    # lint:endignore
    environment => ["PGPASSWORD=${pg_password}"],

    require     => [
      File['/etc/icingadb'],
      Package['icingadb'],
    ] + $initdb_dependencies,

    creates     => '/etc/icingadb/.puppet-dbinit-done',
  }

  $icingadb_config = {
    database => {
      type     => 'pgsql',
      host     => 'localhost',
      database => $pg_dbname,
      user     => $pg_username,
      password => $pg_password,
    },
    redis    => {
      host => 'localhost',
      port => 6379,
    },
  }
  file { '/etc/icingadb/config.yml':
    ensure  => file,
    owner   => 'root',
    group   => 'icingadb',
    mode    => '0440',
    content => stdlib::to_json_pretty($icingadb_config),
    require => Package['icingadb'],
    notify  => Service['icingadb'],
  }

  service { 'redis-server':
    ensure  => running,
    enable  => true,
    require => Package['redis-server'],
  }
  -> service { 'icingadb':
    ensure  => running,
    enable  => true,
    require => [
      File['/etc/icingadb/config.yml'],
      Exec['icingadb-initdb'],
    ],
  }

  class { 'icinga2::feature::icingadb':
    port => 6379,
  }

  #####
  ##### icingadb-web
  #################################################
  if $icingadb_web {
    $api_user = 'icinga-db-web'
    $api_password = $icinga2_icingadb_web_api_password

    icinga2::object::apiuser { $api_user :
      apiuser_name => $api_user,
      password     => $api_password,
      permissions  => ['actions/*', 'objects/modify/*', 'objects/query/*', 'status/query'],
      target       => '/etc/icinga2/conf.d/apiuser.conf',
    }

    ensure_packages([
        'icingadb-web',
    ])
    Class['mon::icinga2::master::icingaweb2']
    -> file { '/etc/icingaweb2/enabledModules/icingadb' :
      ensure => 'link',
      target => '/usr/share/icingaweb2/modules/icingadb',
    }
    file { '/etc/icingaweb2/modules/icingadb':
      ensure => directory,
      owner  => 'root',
      group  => 'root',
      mode   => '0755',
    }
    file { '/etc/icingaweb2/modules/icingadb/config.ini':
      ensure  => file,
      owner   => 'root',
      group   => 'root',
      mode    => '0444',
      # lint:ignore:strict_indent
      content => @(EOF),
        [settings]
        acknowledge_expire = 1
        acknowledge_expire_time = P4W
        acknowledge_notify = 0
        hostdowntime_all_services = 1

        [icingadb]
        resource = "icingadb"
        | EOF
      # lint:endignore
    }
    file { '/etc/icingaweb2/modules/icingadb/commandtransports.ini':
      ensure  => file,
      owner   => 'root',
      group   => 'icingaweb2',
      mode    => '0440',
      # lint:ignore:strict_indent
      content => @("EOF"),
        [icinga2]
        transport = "api"
        host = "localhost"
        port = "5665"
        username = "${api_user}"
        password = "${api_password}"
        | EOF
      # lint:endignore
    }

    icingaweb2::resource::database { 'icingadb':
      type     => 'pgsql',
      host     => 'localhost',
      port     => 5432,
      database => $pg_dbname,
      username => $pg_username,
      password => $pg_password,
      charset  => 'utf8',
    }
  }

  mon::service { 'procs/icingadb': # {{{
    vars => {
      command  => 'icingadb',
      user     => 'icingadb',
      warning  => '1:1',
      critical => '1:',
    },
  } # }}}
  mon::service { 'procs/redis-server': # {{{
    vars => {
      command  => 'redis-server',
      user     => 'redis',
      warning  => '1:1',
      critical => '1:',
    },
  } # }}}
}
