let
  hostKey = "age1lpc6ekm3u4verpk25vammqejd273e5mth4yjkk2gjqq59el5rqcs4k0vdk";
in
{
  "root-password.age".publicKeys = [ hostKey ];
  "tdung0912-password.age".publicKeys = [ hostKey ];
  "wifi-env.age".publicKeys = [ hostKey ];
  "gh-token.age".publicKeys = [ hostKey ];
  "totp-google.age".publicKeys = [ hostKey ];
}
