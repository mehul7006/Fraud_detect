-- 13.13: signing certificates of 15 bank / UPI apps, read 2026-12-02 with `apksigner verify --print-certs -v` from
-- copies installed by Google Play (installer com.android.vending) on a OnePlus Nord CE3 Lite; each app was installed
-- for the reading and removed again (PhonePe: the phone's OPPO preload updated from Play). App signers only - never
-- Google Play's source-stamp certificate. Two certs = key rotation (v3.1). The seeder only adds missing rows.
UPDATE official_apps SET cert_sha256 = 'e64ef4a810b911497b4da58fbbc665cf161ef683015c5f4cf04713a3392e34d1,ea40b45b42db0453b93390f21f45a442ceac10bf55d7bc124cdc3b045b7a5cfe' WHERE package_name = 'com.axis.mobile' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '86734f0ce04de5bce31b1978b5dac7f938feecdfe01908f5a1ae3cdcceb43003' WHERE package_name = 'com.bankofbaroda.mconnect' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = 'cfe8e60dacd95c0ff2886231ef485d039aa3fee3483d33154631aba27327015a' WHERE package_name = 'com.canarabank.mobility' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = 'c204492d7445d35231b2cf32b4f0693bb14cd648bf973ac912a2c13d230d4efc' WHERE package_name = 'com.csam.icici.bank.imobile' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '6ed23b474eac65e9a24ee55340853d662e004312ff4fdafc483329a0c80bd9f2' WHERE package_name = 'com.dreamplug.androidapp' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '44de06ef8a92fa78518fc228a3542f357b54a9582cc356456dbac8521954a429,788100880e87be67072303ebccbf0541618613d908af0866617745ded158b9e1' WHERE package_name = 'com.freecharge.android' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '334f9fb4e397f44312d885ef33039e18fdd18593c9732cce2e6b9a758308afac' WHERE package_name = 'com.hdfcbank.payzapp' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '59d113ad642acad5c24e321e4c05fb1356cd7568c91cf69100dc0fdefc40467a' WHERE package_name = 'com.idfcfirstbank.optimus' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '8fc4fa88da32c933463320e01d6d480c59b73785b6ec4fd6ea0724126f107601' WHERE package_name = 'com.indusind.indie' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = 'ae28956665d15980bb81d08276e16351f9e1af5a91a0076fa809d6e9226345b5' WHERE package_name = 'com.mobikwik_new' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '013c4465b4ee501ee33086bfca2fda4f472ab30158edf996af8832e8c7de9ae3,d9ea830932457cf66cb95e4e8d17db75fceb4fe1ae5d2fa69d3b21902321ac50' WHERE package_name = 'com.msf.kbank.mobile' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '5335bc4961580b2e39cfe661355386636840686ad00b8dc16061d22236aa7d13' WHERE package_name = 'com.phonepe.app' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '435776891f2ca214e3ed167c42f60e47d96fa49e0c9ea76dbd9936fa54f15f42' WHERE package_name = 'com.sbi.lotusintouch' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '84f03f70dd5bd12e7ef5f126d6623f85e3a7d66332cf6e4d2522fbfaf6b54a60' WHERE package_name = 'com.sbi.upi' AND (cert_sha256 IS NULL OR cert_sha256 = '');
UPDATE official_apps SET cert_sha256 = '6cc26cfce7ef3e839102d19da83be4caa855120b351d949287d05a06a2ea65ca' WHERE package_name = 'net.one97.paytm' AND (cert_sha256 IS NULL OR cert_sha256 = '');
