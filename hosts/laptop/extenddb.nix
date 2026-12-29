{
  config,
  pkgs,
  lib,
  ...
}:
let
  home = config.users.users.alex.home;
  state = "${home}/.local/share/cms-extenddb";
  pg = pkgs.postgresql_17.withPackages (ps: [ ps.pgvector ]);
  password = "${state}/admin-password";
  ca = "${state}/.extenddb/tls/cert.pem";
  common = ''
    umask 077
    mkdir -p "${state}"
    chmod 700 "${state}"
    cd "${state}"
  '';
  postgres = pkgs.writeShellApplication {
    name = "cms-postgres";
    runtimeInputs = [ pg ];
    text = ''
      ${common}
      # Only this login can reach the socket. Never listen on a TCP interface.
      if [[ ! -f postgres/PG_VERSION ]]; then
        initdb -D postgres -U extenddb --locale=C -E UTF8 --auth-local=trust --auth-host=reject
      fi
      exec postgres -D postgres -k "${state}" -h "" -c unix_socket_permissions=0700
    '';
  };
  server = pkgs.writeShellApplication {
    name = "cms-extenddb";
    runtimeInputs = [
      pg
      pkgs.extenddb
      pkgs.openssl
      pkgs.gnused
    ];
    text = ''
      ${common}
      export HOME="${state}"
      until pg_isready -q -h "${state}" -U extenddb -d postgres; do sleep 2; done
      if [[ ! -e extenddb.toml ]]; then
        if [[ ! -s admin-password ]]; then
          openssl rand -hex 32 > admin-password
        fi
        export EXTENDDB_ADMIN_USER=admin
        EXTENDDB_ADMIN_PASSWORD=$(<admin-password)
        export EXTENDDB_ADMIN_PASSWORD
        extenddb init --pg-host "${state}" --pg-user extenddb --extenddb-user extenddb_runtime \
          --config extenddb.toml --bind-addr 127.0.0.1
        unset EXTENDDB_ADMIN_PASSWORD
      fi
      sed -Ei \
        -e 's|^#?[[:space:]]*pool_size[[:space:]]*=.*$|pool_size = 20|' \
        -e 's|^#?[[:space:]]*catalog_pool_size[[:space:]]*=.*$|catalog_pool_size = 10|' extenddb.toml
      extenddb migrate --config extenddb.toml --pg-user extenddb --yes
      extenddb settings --config extenddb.toml set control_plane_delay_seconds 0
      extenddb settings --config extenddb.toml set index_propagation_delay_ms 0
      extenddb settings --config extenddb.toml set throttling_enabled false
      exec extenddb serve --config extenddb.toml --port 8443 --foreground
    '';
  };
  agent = program: {
    command = lib.getExe program;
    serviceConfig = {
      KeepAlive = true;
      ThrottleInterval = 10;
      StandardErrorPath = "${home}/Library/Logs/${program.name}.log";
    };
  };
in
{
  launchd.user.agents = {
    cms-postgres = agent postgres;
    cms-extenddb = agent server;
  };
  environment.systemPackages = [ pkgs.extenddb ];
  home-manager.users.alex.home.sessionVariables = {
    CMS_EXTENDDB_ENDPOINT = "https://localhost:8443";
    CMS_EXTENDDB_ADMIN_PASSWORD_PATH = password;
    CMS_EXTENDDB_CA_CERT_PATH = ca;
    NODE_EXTRA_CA_CERTS = ca;
  };
}
