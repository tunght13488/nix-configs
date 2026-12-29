# Virtual host for omx.vm.local
# Serves the locally built OMS frontend bundle as static files.
{ ... }:
{
  serverName = "omx.vm.local";
  root = "/home/tung/code/fc-omx/oms_frontend_main/omx-component-sdk/dist";
  extraConfig = ''
    add_header Access-Control-Allow-Origin "*" always;
  '';

  locations."/" = {
    extraConfig = ''
      try_files $uri $uri/ =404;
    '';
  };
}
