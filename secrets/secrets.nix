let
  workstation = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ0+Pfnxj/rrpUtn9YXFrdFD3s2Wgsy1F8Wz/qFowy0U agenix-workstation";
  media = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBTetQKk5C2s9nQOELtx6FFdEGb6cVQZcPW4Ne4JmwH6 agenix-media";
  laptop = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILG/A1/9NKzvBVm4R7Az+iyzRFx7TegRBhrwi/cbPhsl agenix-laptop";
in
{
  "github-ssh-key.age".publicKeys = [
    workstation
    media
    laptop
  ];
  "npm-access-key.age".publicKeys = [
    workstation
    laptop
  ];

  "media-ssh-key.age".publicKeys = [
    workstation
    laptop
  ];

  "illustration-m365-credential.pfx.age".publicKeys = [
    workstation
    media
  ];
  "illustration-samba-password.age".publicKeys = [
    workstation
    media
  ];

  "openai-key.age".publicKeys = [
    workstation
  ];

  "airvpn-private-key.age".publicKeys = [
    workstation
    media
    laptop
  ];
  "airvpn-preshared-key.age".publicKeys = [
    workstation
    media
    laptop
  ];

  "qbittorrent-password.age".publicKeys = [
    workstation
    media
  ];

  "floccus.export.json.age".publicKeys = [
    workstation
    laptop
  ];

  "github-nix-ci/ageorgeh.token.age".publicKeys = [
    workstation
    laptop
  ];
  "github-withtabstop-renovate-token.age".publicKeys = [
    workstation
    media
    laptop
  ];

  "context7-key.age".publicKeys = [
    workstation
    laptop
  ];
  "openrouter-key.age".publicKeys = [
    workstation
    laptop
  ];

  "typesafe-api-key.age".publicKeys = [
    workstation
    laptop
  ];

  "gemini-api-key.age".publicKeys = [
    workstation
    laptop
  ];

  "monid-api-key.age".publicKeys = [
    workstation
    laptop
  ];
}
