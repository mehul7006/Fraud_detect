-- 13.13: signing certificates of 6 more official apps, read 2026-12-02 with `apksigner verify --print-certs -v` from copies
-- installed by Google Play (installer com.android.vending) on a OnePlus Nord CE3 Lite (Android 14). Google Play's shared
-- source-stamp certificate is NOT included. Two certs = APK Signature Scheme v3.1 rotation (old key for Android < 13,
-- new key for 13+). PhonePe and Snapchat on that phone are OPPO preloads (no Play installer) - not used.
-- The seeder only adds missing rows, so existing databases get the certificates here.
UPDATE official_apps SET cert_sha256 = '5dfba3d8d6cb06f39a2e12db6bac64cedface46811ecd093717aa051ac65ce31' WHERE package_name = 'com.flipkart.android' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = 'c17b8e3e427bfcd99cc65ec24ff53ae917424292d723615b74636468e3223c0b,ce738b164e974bc40d4605a59ff7aec1bcfca8c3a9b01e2333a6c73be5802e59' WHERE package_name = 'com.google.android.apps.nbu.paisa.user' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = 'fbbd7cc8e99bf58cdc03d6fc006b9dabfb5d2b7aea00b69dbcbc783a15aa455b' WHERE package_name = 'com.jio.myjio' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '363863596ea99241eb71b1a985553aa604de3ea3c5f0c546742390e682164e6b,86e17577ebe94bd64ff61590651863fb5a2d125f405fcbbf76ba0fe483a31d91' WHERE package_name = 'com.netflix.mediaclient' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '2f19adeb284eb36f7f07786152b9a1d14b21653203ad0b04ebbf9c73ab6d7625' WHERE package_name = 'in.amazon.mShop.android.shopping' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '7057f0c211efdafad1c9ddcf94151cd4b7645118032540c24cdc2f76b5d4927a' WHERE package_name = 'in.mohalla.sharechat' AND (cert_sha256 IS NULL OR cert_sha256 = '');
