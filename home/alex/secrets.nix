{
  config,
  hostName,
  inputs,
  ...
}:

let
  ssh = config.home.homeDirectory + "/.ssh";
  secrets = inputs.self + "/secrets";
  p = inputs.self.lib.paths { inherit config inputs; };
in

{
  age.identityPaths = [
    "${ssh}/id_ed25519_agenix"
  ];

  age.secrets."github-ssh-key" = {
    file = secrets + "/github-ssh-key.age";
    path = p.keys.github;
    mode = "600";
  };

  age.secrets."media-ssh-key" = {
    file = secrets + "/media-ssh-key.age";
    path = p.keys.media;
    mode = "600";
  };

  age.secrets."npm-access-key" = {
    file = secrets + "/npm-access-key.age";
    mode = "600";
  };

  age.secrets."context7-key" = {
    file = secrets + "/context7-key.age";
    mode = "600";
  };
  age.secrets."openrouter-key" = {
    file = secrets + "/openrouter-key.age";
    mode = "600";
  };

  age.secrets."floccus.export.json" = {
    file = secrets + "/floccus.export.json.age";
    path = config.home.homeDirectory + "/floccus.export.json";
  };

  age.secrets.typesafe-api-key = {
    file = secrets + "/typesafe-api-key.age";
    mode = "600";
  };

  age.secrets.openai-key = {
    enable = hostName == "workstation";
    file = secrets + "/openai-key.age";
    mode = "600";
  };

  age.secrets.gemini-api-key = {
    enable = hostName == "workstation";
    file = secrets + "/gemini-api-key.age";
    mode = "600";
  };

  age.secrets.monid-api-key = {
    file = secrets + "/monid-api-key.age";
    mode = "600";
  };
}
