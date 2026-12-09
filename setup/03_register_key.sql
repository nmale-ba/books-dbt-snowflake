-- Run in Snowsight after generating your key pair in the Mac terminal (see guide, Step 5).
-- Paste the public key text WITHOUT the "-----BEGIN/END PUBLIC KEY-----" lines.

use role accountadmin;

alter user NINADMALE set rsa_public_key = 'MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA4WEGJroosYJ/6UJxbx/xBeeyP8aBN8RheEV+QvKz1/nm2I0nYVmSRhMIU3+a0i0NfNRXitGyZagnEj46Cjjk3Dtr2t1vqPxqtKgYNYhaS/BK6u1mFAEQMgFrlO8801mPvaI/Cr/9y2ErXuNZ0rHOJxCBmCS34KDM+gRo2j0FCHRemraE1NuUZWWDuXCeEwCkxG7VHSDvlS+d7VBD56XLDik2FMJwyU25E27XDe9633tkwshFsWEDixKJVJx4NCwcLW/nTScFM6m1YgYYoBuwRIPWIdCGjL4y2InD0CHuJtnv3Zqmf/CSD+LhCbxzWpEXApbtqQXn7jX3UMbnyMpcYwIDAQAB';

desc user NINADMALE;

select current_organization_name() || '-' || current_account_name();
