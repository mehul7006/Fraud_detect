# FraudShield full test report

_Made by `tools/release/full_check.sh` on 2026-12-05 00:34, code version `79d87f4 Terms: grievance officer address (placeholder split over two lines was missed); Call Shield doc: emergency / helpline numbers and call waiting never cut`._

## Summary

| Step | Result | Tests passed | Failed | Skipped | Time |
|---|---|---|---|---|---|
| 1 Server tests (unit + integration, PostgreSQL) | ✅ PASS | 498 | 0 | 1 | 17 min 29 s |
| 2 App code analysis (flutter analyze) | ✅ PASS |  |  |  | 0 min 23 s |
| 3 App tests (Flutter) | ✅ PASS | 573 | 0 | 1 | 2 min 5 s |
| 4 Android-side tests (Kotlin) | ✅ PASS | 224 | 0 | 2 | 2 min 18 s |
| 5 Live API, one function at a time | ✅ PASS | 33 | 0 | 0 | 0 min 2 s |
| 6 Phone health check (read-only) | ✅ PASS | 15 | 0 | 0 | 0 min 7 s |
| 7 Legal documents filled in | ✅ PASS | 3 | 0 | 0 | 0 min 0 s |

**Total: 1346 tests passed, 0 failed, 4 skipped. Everything works.**

## Link AI model quality (from the server tests)

# model url-v1 on 11480 held-out links

AUC 0.9899 | recall 0.8627 | false positives 0.0149 | precision 0.9833
Gate: AUC >= 0.98, recall >= 0.84, false positives <= 0.02

## Every test, one by one

### Step 1: Server (Java, Spring Boot) - every unit + integration test (498 passed, 0 failed, 1 skipped)

<details><summary><b>AdminDashboardIT</b> - 4 passed</summary>

- ✅ addingToTheBlockListFromTheDashboardWorks
- ✅ adminClearsANumberByTypingIt
- ✅ pageLoadsWithoutLoginUnderAStrictCsp
- ✅ everyApiThePageUsesIsAdminOnly

</details>

<details><summary><b>AdminFeedbackIT</b> - 4 passed</summary>

- ✅ csvImportAddsThreeDomains
- ✅ adminAddsDomainAndNextScanIsMalicious
- ✅ feedbackStoresHostOnlyRejectsDuplicateAndAdminCanCloseToBlocklist
- ✅ normalUserGets403OnAdminEndpointsWithJsonBody

</details>

<details><summary><b>ApiContractIT</b> - 4 passed</summary>

- ✅ apiDocs_arePublic_andListEveryDocumentedEndpoint
- ✅ apiDocs_declareBearerAuth_andPublicAuthEndpoints
- ✅ requestSchemas_matchWhatTheAppSends
- ✅ swaggerUi_isReachable

</details>

<details><summary><b>ApiFlowIT</b> - 20 passed</summary>

- ✅ fileScan_badHashLength_is400
- ✅ heartbeat_scoresRisk_simChangeRaisesIt_andOnlyOneOpenThreat
- ✅ noToken_is401_json
- ✅ duplicateRegister_is409_withStandardErrorShape
- ✅ report_unknownType_is400
- ✅ appsScan_scoresSpamAppHigh_andSystemAppSafe
- ✅ linkHistory_onePerSiteAndApp_andBulkResolveAndClear
- ✅ deleteMe_removesAccountAndData
- ✅ requestIdHeader_isEchoed_andBadOnesReplaced
- ✅ urlScan_blankUrl_is400
- ✅ wrongPassword_is401
- ✅ shortPassword_is400
- ✅ unknownPath_is404_andWrongMethod_is405
- ✅ garbageToken_is401
- ✅ heartbeat_cleanDevice_hasNoThreat
- ✅ malformedJson_is400_withoutLeakingParserDetails
- ✅ urlScan_flagsPhishing_safeForGoogle_andRecordsThreat
- ✅ emptyBody_is400_namingTheField
- ✅ threatLifecycle_reportListResolve_andUsersAreIsolated
- ✅ fileScan_doubleExtensionApk_andKnownHash

</details>

<details><summary><b>AuthTokensIT</b> - 7 passed</summary>

- ✅ afterLogout_oldAccessAndRefreshTokensAreRejected_butANewLoginWorksAtOnce
- ✅ garbageRefreshTokenIs401_notA500
- ✅ refreshRotates_andReusingAnOldRefreshTokenKillsTheWholeLogin
- ✅ loginGivesShortAccessTokenPlusRefreshToken
- ✅ afterLogout_aRecentlyUsedRefreshTokenGetsNoGrace
- ✅ backgroundSessionIsIndependent_andNeedsALogin
- ✅ parallelRenewsOfTheSameTokenDoNotLogTheUserOut

</details>

<details><summary><b>FirebaseAuthIT</b> - 5 passed</summary>

- ✅ unverified_email_is_refused_and_creates_nothing
- ✅ existing_password_user_is_the_same_account_after_verified_sign_in
- ✅ forged_or_garbage_tokens_are_refused
- ✅ verified_firebase_user_gets_tokens_and_an_account
- ✅ sign_up_rules_on_the_password_endpoint

</details>

<details><summary><b>ForwardingIT</b> - 10 passed</summary>

- ✅ differentTypesAndDifferentUsers_doNotBlockEachOther
- ✅ secondForwardingReport_returns200WithSameThreat_noDuplicateRow
- ✅ afterResolving_aNewForwardingReportCreatesANewThreat
- ✅ seedRules_classifyTheSharedCorpus
- ✅ cloneRiskHeartbeats_stillDeduplicate
- ✅ eightSimultaneousReports_createExactlyOneOpenThreat
- ✅ perEventThreats_likeUnexpectedOtp_areNotDeduplicated
- ✅ carrierConfig_requiresLogin_andReturnsRulesWithVersion
- ✅ everySeedRule_compilesAndIsWithinLimits
- ✅ carrierConfig_supportsEtag_304WhenUnchanged

</details>

<details><summary><b>GuardianIT</b> - 4 passed</summary>

- ✅ aLaterCriticalUpgradesTheOpenSimSwapAndAlertsTheGuardian
- ✅ wrongCodesOwnCodeLimitAndRemoval
- ✅ inviteAcceptAndAWhoAndWhenOnlyAlertToTheGuardian
- ✅ codeGuessingIsStoppedAfterTenWrongCodesAnHour

</details>

<details><summary><b>LogScrubbingIT</b> - 1 passed</summary>

- ✅ personalDataNeverReachesTheLog(CapturedOutput)

</details>

<details><summary><b>PasswordLoginOffIT</b> - 1 passed</summary>

- ✅ password_register_and_login_are_gone_firebase_stays

</details>

<details><summary><b>Phase10IT</b> - 2 passed</summary>

- ✅ brands_table_is_seeded_and_used
- ✅ fake_flipkart_link_names_the_real_site

</details>

<details><summary><b>Phase12IT</b> - 2 passed</summary>

- ✅ signed_full_list_then_delta_only
- ✅ domain_check_is_domain_only_and_leaves_no_trace(CapturedOutput)

</details>

<details><summary><b>Phase13IT</b> - 3 passed</summary>

- ✅ domain_categories_sync_signed_and_delta
- ✅ combined_app_scan_new_and_old_clients
- ✅ official_registry_and_categories

</details>

<details><summary><b>Phase14IT</b> - 1 passed</summary>

- ✅ consent_required_and_no_trace(CapturedOutput)

</details>

<details><summary><b>Phase15IT</b> - 5 passed</summary>

- ✅ oneUserTwentyReports_andTwentyNewAccounts_doNotMarkAnything(CapturedOutput)
- ✅ fiveTrustedReports_markSuspicious_thenModeratorConfirmBlocksTheSite
- ✅ reportedVpaAndCollectQrAreFlagged_normalPaymentIsSafe
- ✅ careNumbers_officialIsOfficial_fakeMobileForABrandIsFake_reportedNumberIsFlagged
- ✅ fourLiveScamSignals_raiseOneCriticalThreat_twoDoNot

</details>

<details><summary><b>Phase16IT</b> - 1 passed</summary>

- ✅ call_guard_end_to_end(CapturedOutput)

</details>

<details><summary><b>Phase18IT</b> - 1 passed</summary>

- ✅ meta_and_file_per_flavour

</details>

<details><summary><b>Phase5IT</b> - 2 passed</summary>

- ✅ threatSummaryCounts
- ✅ fileWithPdfLaunchFlagIsMalicious

</details>

<details><summary><b>Phase6IT</b> - 10 passed</summary>

- ✅ firstScanMarksNothingNewButStillRecordsAMaliciousAppOnce
- ✅ adminMarksPackageBadAndItIsAlwaysMalicious
- ✅ knownGoodAppIsNeverFlaggedEvenWithManyNotifications
- ✅ optInLabelsAreStoredOncePerAppAndExportedForTuning
- ✅ seedLoadsAtLeast500KnownGoodAppsAndEachIsTrustedFromPlay
- ✅ sideloadedCopyWithAKnownGoodNameIsScoredNormally
- ✅ unknownPackageIsScoredNormally
- ✅ csvImportAddsUpdatesAndReportsBadRows
- ✅ knownCertificate_realAppSafe_lookAlikeFlaggedAsFake
- ✅ newRiskyAppIsMarkedOnceAndRecordedOnce

</details>

<details><summary><b>Phase7IT</b> - 6 passed</summary>

- ✅ loginCodeThenSimSwap_isATakeoverToo
- ✅ secondDeviceWithDifferentFingerprint_isNotAClone
- ✅ newDeviceThenLoginCode_withinMinutes_raisesOneCriticalTakeover
- ✅ loginCodeAlone_onTheOnlyPhone_isNotATakeover
- ✅ secondDeviceWithIdenticalFingerprintOnSameAccount_adds50AndRaisesCloneRisk
- ✅ unrelatedThreatPlusNewDevice_isNotATakeover

</details>

<details><summary><b>PrivacyDeletionIT</b> - 2 passed</summary>

- ✅ deleteMe_leavesNoRowInAnyUserTable
- ✅ everyForeignKeyToUsersCascades

</details>

<details><summary><b>PushIT</b> - 3 passed</summary>

- ✅ threatsThePhoneReportedItself_areNotPushedBack
- ✅ takeoverDetectedOnTheServer_isPushedToEveryDeviceOfTheUser_withoutPersonalData
- ✅ anUnregisteredTokenIsForgotten

</details>

<details><summary><b>RateLimitIT</b> - 3 passed</summary>

- ✅ healthCheckIsNeverLimited
- ✅ loginAndRegister_areLimitedPerIp_with429RetryAfterAndStandardErrorShape
- ✅ apiCalls_areLimitedPerUser_notPerIp

</details>

<details><summary><b>SecurityHeadersIT</b> - 5 passed</summary>

- ✅ corsPreflight_namedOriginAllowed_anyOtherRefused
- ✅ hstsOnlyOverHttps
- ✅ appRequestsWithoutAnOriginAreUnaffected
- ✅ publicPrivacyAndDeletionPages_noLogin_noScripts
- ✅ everyApiResponseCarriesTheSecurityHeaders_evenErrors

</details>

<details><summary><b>FirebaseAuthTest</b> - 8 passed</summary>

- ✅ email_rules
- ✅ valid_token
- ✅ rejects_hmac_signed_token
- ✅ unverified_email_is_reported_not_hidden
- ✅ password_rules
- ✅ parses_google_certificate_list
- ✅ rejects_wrong_audience_issuer_expiry_and_subject
- ✅ rejects_bad_signature_unknown_key_and_garbage

</details>

<details><summary><b>BlocklistFileServiceTest</b> - 2 passed</summary>

- ✅ broken_files_are_refused_and_the_last_good_one_kept
- ✅ valid_files_are_described_and_signed

</details>

<details><summary><b>CallGuardTest</b> - 36 passed</summary>

- ✅ short_codes_odd_lengths_and_junk_have_no_canonical_form
- ✅ trai_series_odd_lengths_and_foreign_codes
- ✅ hash_is_sha256_hex_of_the_canonical_text
- ✅ canonical_signed_text
- ✅ every_way_of_writing_an_indian_number_is_the_same_number
- ✅ new_accounts_count_less
- ✅ thirty_samples(String, String)[1]
- ✅ thirty_samples(String, String)[2]
- ✅ thirty_samples(String, String)[3]
- ✅ thirty_samples(String, String)[4]
- ✅ thirty_samples(String, String)[5]
- ✅ thirty_samples(String, String)[6]
- ✅ thirty_samples(String, String)[7]
- ✅ thirty_samples(String, String)[8]
- ✅ thirty_samples(String, String)[9]
- ✅ thirty_samples(String, String)[10]
- ✅ thirty_samples(String, String)[11]
- ✅ thirty_samples(String, String)[12]
- ✅ thirty_samples(String, String)[13]
- ✅ thirty_samples(String, String)[14]
- ✅ thirty_samples(String, String)[15]
- ✅ thirty_samples(String, String)[16]
- ✅ thirty_samples(String, String)[17]
- ✅ thirty_samples(String, String)[18]
- ✅ thirty_samples(String, String)[19]
- ✅ thirty_samples(String, String)[20]
- ✅ thirty_samples(String, String)[21]
- ✅ thirty_samples(String, String)[22]
- ✅ thirty_samples(String, String)[23]
- ✅ thirty_samples(String, String)[24]
- ✅ thirty_samples(String, String)[25]
- ✅ thirty_samples(String, String)[26]
- ✅ thirty_samples(String, String)[27]
- ✅ thirty_samples(String, String)[28]
- ✅ thirty_samples(String, String)[29]
- ✅ thirty_samples(String, String)[30]

</details>

<details><summary><b>ProdConfigGuardTest</b> - 7 passed</summary>

- ✅ namesEveryMissingVariable
- ✅ rejectsShortSecret
- ✅ rejectsDevOrEmptyDbPassword
- ✅ acceptsStrongConfigInProd
- ✅ unresolvedPlaceholderCountsAsMissing
- ✅ rejectsDevAndDefaultSecrets
- ✅ doesNothingOutsideProd

</details>

<details><summary><b>ExplainServiceTest</b> - 4 passed</summary>

- ✅ ai_wording_is_cached_by_reason_set_and_bad_answers_are_ignored
- ✅ ten_sample_verdicts_are_explained_in_two_sentences_or_less
- ✅ prompt_injection_never_reaches_the_prompt
- ✅ every_reason_code_has_english_and_hindi_text

</details>

<details><summary><b>GuardianWhyTest</b> - 2 passed</summary>

- ✅ unknown_codes_and_free_text_are_never_forwarded
- ✅ call_shield_reasons_become_plain_sentences

</details>

<details><summary><b>LogScrubberTest</b> - 4 passed</summary>

- ✅ urlQueryStringsAreDropped_hostAndPathKept
- ✅ harmlessTextIsUntouched
- ✅ emailsAreMasked
- ✅ tokensAndPhoneNumbersAreMasked

</details>

<details><summary><b>DomainNormalizerTest</b> - 30 passed</summary>

- ✅ ip_and_empty_inputs
- ✅ cuts_domains(String, String, String, String, String)[1]
- ✅ cuts_domains(String, String, String, String, String)[2]
- ✅ cuts_domains(String, String, String, String, String)[3]
- ✅ cuts_domains(String, String, String, String, String)[4]
- ✅ cuts_domains(String, String, String, String, String)[5]
- ✅ cuts_domains(String, String, String, String, String)[6]
- ✅ cuts_domains(String, String, String, String, String)[7]
- ✅ cuts_domains(String, String, String, String, String)[8]
- ✅ cuts_domains(String, String, String, String, String)[9]
- ✅ cuts_domains(String, String, String, String, String)[10]
- ✅ cuts_domains(String, String, String, String, String)[11]
- ✅ cuts_domains(String, String, String, String, String)[12]
- ✅ cuts_domains(String, String, String, String, String)[13]
- ✅ cuts_domains(String, String, String, String, String)[14]
- ✅ cuts_domains(String, String, String, String, String)[15]
- ✅ cuts_domains(String, String, String, String, String)[16]
- ✅ cuts_domains(String, String, String, String, String)[17]
- ✅ cuts_domains(String, String, String, String, String)[18]
- ✅ cuts_domains(String, String, String, String, String)[19]
- ✅ cuts_domains(String, String, String, String, String)[20]
- ✅ cuts_domains(String, String, String, String, String)[21]
- ✅ cuts_domains(String, String, String, String, String)[22]
- ✅ cuts_domains(String, String, String, String, String)[23]
- ✅ cuts_domains(String, String, String, String, String)[24]
- ✅ cuts_domains(String, String, String, String, String)[25]
- ✅ cuts_domains(String, String, String, String, String)[26]
- ✅ cuts_domains(String, String, String, String, String)[27]
- ✅ cuts_domains(String, String, String, String, String)[28]
- ✅ decodes_punycode_and_spots_mixed_scripts

</details>

<details><summary><b>LookalikeMatcherTest</b> - 114 passed</summary>

- ✅ fakes_on_google_hosting_still_flagged(String)[1]
- ✅ fakes_on_google_hosting_still_flagged(String)[2]
- ✅ fakes_on_google_hosting_still_flagged(String)[3]
- ✅ fakes_on_google_hosting_still_flagged(String)[4]
- ✅ typo_rules
- ✅ popular_platform_with_brand_and_bait_in_subdomain_is_flagged
- ✅ brand_only_in_path_is_weak
- ✅ google_owned_api_hosts_are_not_fakes(String)[1]
- ✅ google_owned_api_hosts_are_not_fakes(String)[2]
- ✅ google_owned_api_hosts_are_not_fakes(String)[3]
- ✅ google_owned_api_hosts_are_not_fakes(String)[4]
- ✅ google_owned_api_hosts_are_not_fakes(String)[5]
- ✅ tranco_false_alarms_stay_below_malicious(String)[1]
- ✅ tranco_false_alarms_stay_below_malicious(String)[2]
- ✅ tranco_false_alarms_stay_below_malicious(String)[3]
- ✅ tranco_false_alarms_stay_below_malicious(String)[4]
- ✅ tranco_false_alarms_stay_below_malicious(String)[5]
- ✅ tranco_false_alarms_stay_below_malicious(String)[6]
- ✅ tranco_false_alarms_stay_below_malicious(String)[7]
- ✅ tranco_false_alarms_stay_below_malicious(String)[8]
- ✅ tranco_false_alarms_stay_below_malicious(String)[9]
- ✅ tranco_false_alarms_stay_below_malicious(String)[10]
- ✅ tranco_false_alarms_stay_below_malicious(String)[11]
- ✅ tranco_false_alarms_stay_below_malicious(String)[12]
- ✅ tranco_false_alarms_stay_below_malicious(String)[13]
- ✅ tranco_false_alarms_stay_below_malicious(String)[14]
- ✅ tranco_false_alarms_stay_below_malicious(String)[15]
- ✅ short_name_typos_are_suspicious(String, String)[1]
- ✅ short_name_typos_are_suspicious(String, String)[2]
- ✅ short_name_typos_are_suspicious(String, String)[3]
- ✅ short_name_typos_are_suspicious(String, String)[4]
- ✅ short_name_typos_are_suspicious(String, String)[5]
- ✅ flags_other_brands(String, String)[1]
- ✅ flags_other_brands(String, String)[2]
- ✅ flags_other_brands(String, String)[3]
- ✅ flags_other_brands(String, String)[4]
- ✅ flags_other_brands(String, String)[5]
- ✅ flags_other_brands(String, String)[6]
- ✅ flags_other_brands(String, String)[7]
- ✅ flags_other_brands(String, String)[8]
- ✅ flags_other_brands(String, String)[9]
- ✅ flags_other_brands(String, String)[10]
- ✅ flags_other_brands(String, String)[11]
- ✅ flags_other_brands(String, String)[12]
- ✅ flags_other_brands(String, String)[13]
- ✅ flags_other_brands(String, String)[14]
- ✅ flags_other_brands(String, String)[15]
- ✅ flags_other_brands(String, String)[16]
- ✅ flags_other_brands(String, String)[17]
- ✅ flags_other_brands(String, String)[18]
- ✅ flags_other_brands(String, String)[19]
- ✅ flags_other_brands(String, String)[20]
- ✅ flags_other_brands(String, String)[21]
- ✅ flags_other_brands(String, String)[22]
- ✅ flags_other_brands(String, String)[23]
- ✅ flags_other_brands(String, String)[24]
- ✅ registry_has_200_brands_each_with_an_official_domain
- ✅ leaves_real_and_unrelated_sites_alone(String)[1]
- ✅ leaves_real_and_unrelated_sites_alone(String)[2]
- ✅ leaves_real_and_unrelated_sites_alone(String)[3]
- ✅ leaves_real_and_unrelated_sites_alone(String)[4]
- ✅ leaves_real_and_unrelated_sites_alone(String)[5]
- ✅ leaves_real_and_unrelated_sites_alone(String)[6]
- ✅ leaves_real_and_unrelated_sites_alone(String)[7]
- ✅ leaves_real_and_unrelated_sites_alone(String)[8]
- ✅ leaves_real_and_unrelated_sites_alone(String)[9]
- ✅ leaves_real_and_unrelated_sites_alone(String)[10]
- ✅ leaves_real_and_unrelated_sites_alone(String)[11]
- ✅ leaves_real_and_unrelated_sites_alone(String)[12]
- ✅ leaves_real_and_unrelated_sites_alone(String)[13]
- ✅ leaves_real_and_unrelated_sites_alone(String)[14]
- ✅ leaves_real_and_unrelated_sites_alone(String)[15]
- ✅ leaves_real_and_unrelated_sites_alone(String)[16]
- ✅ leaves_real_and_unrelated_sites_alone(String)[17]
- ✅ leaves_real_and_unrelated_sites_alone(String)[18]
- ✅ leaves_real_and_unrelated_sites_alone(String)[19]
- ✅ leaves_real_and_unrelated_sites_alone(String)[20]
- ✅ leaves_real_and_unrelated_sites_alone(String)[21]
- ✅ leaves_real_and_unrelated_sites_alone(String)[22]
- ✅ leaves_real_and_unrelated_sites_alone(String)[23]
- ✅ leaves_real_and_unrelated_sites_alone(String)[24]
- ✅ leaves_real_and_unrelated_sites_alone(String)[25]
- ✅ leaves_real_and_unrelated_sites_alone(String)[26]
- ✅ leaves_real_and_unrelated_sites_alone(String)[27]
- ✅ leaves_real_and_unrelated_sites_alone(String)[28]
- ✅ leaves_real_and_unrelated_sites_alone(String)[29]
- ✅ leaves_real_and_unrelated_sites_alone(String)[30]
- ✅ leaves_real_and_unrelated_sites_alone(String)[31]
- ✅ leaves_real_and_unrelated_sites_alone(String)[32]
- ✅ leaves_real_and_unrelated_sites_alone(String)[33]
- ✅ leaves_real_and_unrelated_sites_alone(String)[34]
- ✅ leaves_real_and_unrelated_sites_alone(String)[35]
- ✅ leaves_real_and_unrelated_sites_alone(String)[36]
- ✅ leaves_real_and_unrelated_sites_alone(String)[37]
- ✅ leaves_real_and_unrelated_sites_alone(String)[38]
- ✅ leaves_real_and_unrelated_sites_alone(String)[39]
- ✅ leaves_real_and_unrelated_sites_alone(String)[40]
- ✅ leaves_real_and_unrelated_sites_alone(String)[41]
- ✅ leaves_real_and_unrelated_sites_alone(String)[42]
- ✅ leaves_real_and_unrelated_sites_alone(String)[43]
- ✅ leaves_real_and_unrelated_sites_alone(String)[44]
- ✅ leaves_real_and_unrelated_sites_alone(String)[45]
- ✅ flags_fake_flipkart(String)[1]
- ✅ flags_fake_flipkart(String)[2]
- ✅ flags_fake_flipkart(String)[3]
- ✅ flags_fake_flipkart(String)[4]
- ✅ flags_fake_flipkart(String)[5]
- ✅ flags_fake_flipkart(String)[6]
- ✅ flags_fake_flipkart(String)[7]
- ✅ flags_fake_flipkart(String)[8]
- ✅ flags_fake_flipkart(String)[9]
- ✅ flags_fake_flipkart(String)[10]
- ✅ flags_fake_flipkart(String)[11]
- ✅ flags_fake_flipkart(String)[12]

</details>

<details><summary><b>MessageModelTest</b> - 1 passed</summary>

- ✅ same_probabilities_as_training

</details>

<details><summary><b>MessageModelServiceTest</b> - 2 passed</summary>

- ✅ newest_version_is_published_and_signed
- ✅ broken_models_are_refused_and_the_last_good_one_kept

</details>

<details><summary><b>MlScoreServiceTest</b> - 4 passed</summary>

- ✅ java_features_and_score_match_training
- ✅ model_adds_its_score_only_for_unknown_sites
- ✅ the_model_alone_never_flags_a_site
- ✅ missing_or_mismatched_model_means_rules_only

</details>

<details><summary><b>ModelGateTest</b> - 2 passed</summary>

- ✅ shipped_model_keeps_its_quality_on_held_out_domains
- ✅ a_degraded_model_fails_the_gate

</details>

<details><summary><b>CareNumberServiceTest</b> - 7 passed</summary>

- ✅ communityReports
- ✅ officialNumbersInAnyWritingAreOfficial
- ✅ everyDirectoryRowIsFromTheBrandsOwnWebsite
- ✅ fakeNumbersForAKnownBrandAreFlagged
- ✅ brandWithoutDirectoryAndNoBrand
- ✅ brandMatching
- ✅ numberStoreIsReadByHashPrefixOnly

</details>

<details><summary><b>CrowdReportServiceTest</b> - 8 passed</summary>

- ✅ moderatorDecisions
- ✅ queueShowsSuspiciousAndBusyItems
- ✅ falseReportersLoseTrust
- ✅ hashOnlyReportsMatchValueReports_andNoRawUpiIsKept
- ✅ fiveTrustedUsersMakeItSuspicious
- ✅ newAccountsWeighLittle
- ✅ dailyCap
- ✅ oneUserTwentyTimesCountsOnce

</details>

<details><summary><b>SafetyValuesTest</b> - 4 passed</summary>

- ✅ numbersLoseCountryCodeAndTrunkZero
- ✅ upiIdsAreCaseInsensitive
- ✅ hashFormat
- ✅ linksAreReducedToTheHost

</details>

<details><summary><b>ScamSessionServiceTest</b> - 7 passed</summary>

- ✅ shortCallsAndCallsFromContactsDoNotCount
- ✅ oldSignalsArePurged
- ✅ anotherUsersSignalsAreNotMixedIn
- ✅ fourSignalsInTenMinutes_raiseOneCritical
- ✅ twoSignalsStayBelow
- ✅ signalsSpreadOverMoreThanTheWindow_doNothing
- ✅ callPlusScreenShareApp_plusOneMore_isAWarningOnly

</details>

<details><summary><b>UpiScanServiceTest</b> - 9 passed</summary>

- ✅ scanToReceiveMoneyTrickIsFlagged
- ✅ brandNameOnAPersonalIdIsFlagged
- ✅ queryDecoding
- ✅ newVpaOnlyAddsToOtherSigns
- ✅ reportedVpaIsFlagged
- ✅ ordinaryPersonAndShopAreSafe
- ✅ invalidInputsAndUnknownHandles
- ✅ collectRequestQrIsFlagged
- ✅ mandateIsCalledOut

</details>

<details><summary><b>JwtServiceTest</b> - 3 passed</summary>

- ✅ tokenSignedWithAnotherKeyIsRejected
- ✅ expiredTokenIsRejected
- ✅ validTokenCarriesUserRoleAndMillisecondIssueTime

</details>

<details><summary><b>AdAbuseAccuracyTest</b> - 2 passed, 1 skipped</summary>

- ✅ precisionIsAtLeast90PercentOn30LabelledApps
- ⏭ precisionIsAtLeast90PercentOnRealBetaLabels
- ✅ realLabSet_reportsHonestNumbers_andNeverGetsWorse

</details>

<details><summary><b>AppAccuracyTest</b> - 1 passed</summary>

- ✅ precision_at_least_90_and_recall_at_least_85_percent

</details>

<details><summary><b>AppPrivacyServiceTest</b> - 28 passed</summary>

- ✅ official_registry_and_fake_names
- ✅ categories_from_name_package_and_android
- ✅ trackers_and_domains
- ✅ domain_categories
- ✅ trojan_pattern_says_sideloaded_once_and_keeps_the_score
- ✅ combined_result_and_old_clients
- ✅ twenty_sample_apps(String, String, String, String, String, String)[1]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[2]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[3]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[4]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[5]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[6]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[7]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[8]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[9]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[10]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[11]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[12]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[13]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[14]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[15]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[16]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[17]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[18]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[19]
- ✅ twenty_sample_apps(String, String, String, String, String, String)[20]
- ✅ genuine_official_apps_are_never_flagged
- ✅ phone_maker_apps_and_app_stores_are_not_sideloaded_or_leaky

</details>

<details><summary><b>AppTrustTest</b> - 6 passed</summary>

- ✅ certificateFormatsAreNormalised
- ✅ wrongCertificateIsFakeEvenFromPlay
- ✅ unknownCertificateTrustsOnlyGooglePlayInstalls
- ✅ matchingCertificateIsGenuine
- ✅ rotatedCertificatesAnyMatchIsGenuine
- ✅ knownCertificateButClientSentNoneIsNotTrustedByName

</details>

<details><summary><b>BlocklistServiceTest</b> - 2 passed</summary>

- ✅ csvImportCountsAddedSkippedAndErrors
- ✅ normaliseStripsSchemePathWwwAndCase

</details>

<details><summary><b>CarrierClassifierTest</b> - 5 passed</summary>

- ✅ onlyFirst500CharactersAreExamined
- ✅ kindIsCaseInsensitive
- ✅ noMatchIsUnknown_andNullOrBlankIsUnknown
- ✅ brokenOrOversizedRegexIsSkipped_notFatal
- ✅ lowerPriorityNumberWinsRegardlessOfListOrder

</details>

<details><summary><b>FileReputationTest</b> - 12 passed</summary>

- ✅ disabledClientLeavesScanUntouched
- ✅ cacheAndRateLimitProtectTheQuota
- ✅ parsesEngineCounts
- ✅ unknownHashKeepsScore
- ✅ unknownFlagsAreIgnoredAndRequestWithoutFlagsStillWorks
- ✅ timeoutAndServerErrorDoNotFailTheScan
- ✅ clientSendsOnlyTheHashInThePathAndKeyInHeader
- ✅ pdfWithJavaScriptIsSuspicious
- ✅ maliciousResultRaisesScoreAndAddsReason
- ✅ pdfWithLaunchIsMalicious
- ✅ cleanPdfStaysBelow30
- ✅ docxWithMacroFlagIsSuspicious

</details>

<details><summary><b>GoldenVerdictsTest</b> - 1 passed</summary>

- ✅ verdicts_are_stable

</details>

<details><summary><b>KnownGoodSeedTest</b> - 3 passed</summary>

- ✅ remoteAccessAppsAreNeverOnTheKnownGoodList
- ✅ lookAlikePackageFoundDuringVerificationIsNotListed
- ✅ atLeast500DistinctValidPackages

</details>

<details><summary><b>ReputationTest</b> - 7 passed</summary>

- ✅ matchGivesScore60
- ✅ failuresAreNotCachedButSuccessesAre
- ✅ scanAddsReasonWhenListedAndSurvivesProviderFailure
- ✅ emptyAnswerGivesZero
- ✅ secondScanIsFast
- ✅ serverErrorGivesNullNotException
- ✅ timeoutGivesNull

</details>

<details><summary><b>ScanServicesTest</b> - 8 passed</summary>

- ✅ seeded_malware_keys_flag_any_name_but_shared_keys_never
- ✅ lookalikeLinkNamesBrandAndRealSite
- ✅ normalUrlIsSafe
- ✅ blocklistCoversSubdomains
- ✅ doubleExtensionApkIsMalicious
- ✅ known_bad_signing_key_flags_any_package_but_never_a_good_apps_key
- ✅ phishingUrlIsFlagged
- ✅ adSpammerScoresHigh

</details>

<details><summary><b>TakeoverServiceTest</b> - 3 passed</summary>

- ✅ bothSignalsInsideTheWindow_raiseCriticalTakeover
- ✅ theAccountsFirstPhoneIsNeverANewDevice
- ✅ sameSignalsElevenMinutesLater_doNothing

</details>

<details><summary><b>UrlAccuracyTest</b> - 1 passed</summary>

- ✅ precision_at_least_95_and_recall_at_least_90_percent

</details>

<details><summary><b>AddressGuardTest</b> - 39 passed</summary>

- ✅ public_addresses_are_allowed(String)[1]
- ✅ public_addresses_are_allowed(String)[2]
- ✅ public_addresses_are_allowed(String)[3]
- ✅ public_addresses_are_allowed(String)[4]
- ✅ public_addresses_are_allowed(String)[5]
- ✅ public_addresses_are_allowed(String)[6]
- ✅ public_addresses_are_allowed(String)[7]
- ✅ private_and_reserved_addresses_are_refused(String)[1]
- ✅ private_and_reserved_addresses_are_refused(String)[2]
- ✅ private_and_reserved_addresses_are_refused(String)[3]
- ✅ private_and_reserved_addresses_are_refused(String)[4]
- ✅ private_and_reserved_addresses_are_refused(String)[5]
- ✅ private_and_reserved_addresses_are_refused(String)[6]
- ✅ private_and_reserved_addresses_are_refused(String)[7]
- ✅ private_and_reserved_addresses_are_refused(String)[8]
- ✅ private_and_reserved_addresses_are_refused(String)[9]
- ✅ private_and_reserved_addresses_are_refused(String)[10]
- ✅ private_and_reserved_addresses_are_refused(String)[11]
- ✅ private_and_reserved_addresses_are_refused(String)[12]
- ✅ private_and_reserved_addresses_are_refused(String)[13]
- ✅ private_and_reserved_addresses_are_refused(String)[14]
- ✅ private_and_reserved_addresses_are_refused(String)[15]
- ✅ private_and_reserved_addresses_are_refused(String)[16]
- ✅ private_and_reserved_addresses_are_refused(String)[17]
- ✅ private_and_reserved_addresses_are_refused(String)[18]
- ✅ private_and_reserved_addresses_are_refused(String)[19]
- ✅ private_and_reserved_addresses_are_refused(String)[20]
- ✅ private_and_reserved_addresses_are_refused(String)[21]
- ✅ private_and_reserved_addresses_are_refused(String)[22]
- ✅ private_and_reserved_addresses_are_refused(String)[23]
- ✅ private_and_reserved_addresses_are_refused(String)[24]
- ✅ private_and_reserved_addresses_are_refused(String)[25]
- ✅ private_and_reserved_addresses_are_refused(String)[26]
- ✅ private_and_reserved_addresses_are_refused(String)[27]
- ✅ private_and_reserved_addresses_are_refused(String)[28]
- ✅ private_and_reserved_addresses_are_refused(String)[29]
- ✅ private_and_reserved_addresses_are_refused(String)[30]
- ✅ fetcher_never_connects_to_private_targets
- ✅ names_that_resolve_to_private_addresses_are_refused_dns_rebinding

</details>

<details><summary><b>DomainIntelAndBudgetTest</b> - 8 passed</summary>

- ✅ only_the_brands_own_short_link_domains_are_trusted
- ✅ rdap_facts_and_score
- ✅ official_and_popular_sites_are_not_fetched
- ✅ slow_site_and_slow_registry_still_answer_within_3_seconds_then_cache
- ✅ the_checker_looks_like_an_ordinary_phone_browser
- ✅ rdap_timeout_or_unknown_registry_degrades
- ✅ new_domain_adds_to_the_score
- ✅ fake_page_behind_a_harmless_name_is_caught_by_the_page_check

</details>

<details><summary><b>PageCheckTest</b> - 7 passed</summary>

- ✅ fetcher_drops_query_and_credentials_and_reads_html
- ✅ the_same_page_on_the_official_site_is_not_judged
- ✅ parses_the_fake_page
- ✅ hindi_page_and_meta_refresh_and_password_over_http
- ✅ ordinary_shop_that_mentions_a_brand_is_fine
- ✅ logo_hash_match_is_reported
- ✅ fake_flipkart_page_on_unknown_site_is_malicious_and_says_so

</details>

<details><summary><b>TlsRedirectTest</b> - 5 passed</summary>

- ✅ more_than_five_redirects_is_reported
- ✅ certificate_for_another_site_is_detected
- ✅ matching_and_untrusted_certificates
- ✅ four_hop_redirect_chain_is_followed_and_reported
- ✅ body_is_capped_and_deadline_respected

</details>

### Step 3: App (Flutter) - every test (573 passed, 0 failed, 1 skipped)

<details><summary><b>api_client_test.dart</b> - 24 passed</summary>

- ✅ 2.2 auth + token storage login stores token and later requests send it as Bearer
- ✅ 2.2 auth + token storage login retries by itself when the server cannot be reached, then succeeds
- ✅ 2.2 auth + token storage login gives up after the retries and reports the error
- ✅ 2.2 auth + token storage a wrong password is not retried
- ✅ 2.2 auth + token storage session survives restart: loadToken reads the stored token
- ✅ 2.2 auth + token storage loadToken is false when nothing stored
- ✅ 2.2 auth + token storage logout clears memory and storage, and stops sending the header
- ✅ 2.2 auth + token storage register posts email and password as JSON
- ✅ 2.2 auth + token storage missing token in login response is an error, nothing stored
- ✅ 8.9 https only in release release refuses http, allows https
- ✅ 8.9 https only in release debug may use the local emulator backend over http
- ✅ 8.2 refresh tokens an expired access token is renewed once, quietly, and the call succeeds
- ✅ 8.2 refresh tokens several calls failing at once share ONE refresh (a second one would look like token theft)
- ✅ 8.2 refresh tokens refresh refused -> session expired, back to login
- ✅ 8.2 refresh tokens offline while renewing does NOT log the user out
- ✅ 8.2 refresh tokens logout tells the server, then forgets both tokens
- ✅ 8.2 refresh tokens a token saved by an older app version (plain string) still loads
- ✅ error mapping (matches backend ErrorBody) 401 / 409 / 400 become ApiException with status and message
- ✅ error mapping (matches backend ErrorBody) non-JSON error body (proxy/gateway) does not crash parsing
- ✅ scanning calls scanUrl posts url and sourceApp, returns verdict
- ✅ scanning calls scanFile sends only hash, name, size, source and header - never the path
- ✅ scanning calls scanFile sends only known flag names, at most 10 (5.6)
- ✅ scanning calls threats with status adds the query
- ✅ scanning calls resolve posts to /threats/{id}/resolve and accepts empty 204

</details>

<details><summary><b>app_detail_test.dart</b> - 3 passed</summary>

- ✅ fake app: real name, what it can access, why
- ✅ buttons: block internet (toggle), remove permissions, uninstall, ignore
- ✅ protection on but no traffic yet: says nothing was seen, not "turn it on"

</details>

<details><summary><b>accessibility_test.dart</b> - 157 passed</summary>

- ✅ shield ring is read as words, quick-action labels are never cut off at 200 % text
- ✅ login: TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ login: TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ login: 200 % text in en - nothing overflows
- ✅ login: 200 % text in hi - nothing overflows
- ✅ login (Firebase: Google + forgot password): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ login (Firebase: Google + forgot password): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ login (Firebase: Google + forgot password): 200 % text in en - nothing overflows
- ✅ login (Firebase: Google + forgot password): 200 % text in hi - nothing overflows
- ✅ verify email: TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ verify email: TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ verify email: 200 % text in en - nothing overflows
- ✅ verify email: 200 % text in hi - nothing overflows
- ✅ dashboard: TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ dashboard: TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ dashboard: 200 % text in en - nothing overflows
- ✅ dashboard: 200 % text in hi - nothing overflows
- ✅ dashboard (worst case: forwarding unknown, offline, risky apps): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ dashboard (worst case: forwarding unknown, offline, risky apps): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ dashboard (worst case: forwarding unknown, offline, risky apps): 200 % text in en - nothing overflows
- ✅ dashboard (worst case: forwarding unknown, offline, risky apps): 200 % text in hi - nothing overflows
- ✅ threats: TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ threats: TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ threats: 200 % text in en - nothing overflows
- ✅ threats: 200 % text in hi - nothing overflows
- ✅ settings: TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ settings: TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ settings: 200 % text in en - nothing overflows
- ✅ settings: 200 % text in hi - nothing overflows
- ✅ risky apps: TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ risky apps: TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ risky apps: 200 % text in en - nothing overflows
- ✅ risky apps: 200 % text in hi - nothing overflows
- ✅ sms audit: TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ sms audit: TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ sms audit: 200 % text in en - nothing overflows
- ✅ sms audit: 200 % text in hi - nothing overflows
- ✅ sms forwarding: TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ sms forwarding: TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ sms forwarding: 200 % text in en - nothing overflows
- ✅ sms forwarding: 200 % text in hi - nothing overflows
- ✅ secure whatsapp (attack in progress): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ secure whatsapp (attack in progress): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ secure whatsapp (attack in progress): 200 % text in en - nothing overflows
- ✅ secure whatsapp (attack in progress): 200 % text in hi - nothing overflows
- ✅ secure whatsapp (all clear): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ secure whatsapp (all clear): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ secure whatsapp (all clear): 200 % text in en - nothing overflows
- ✅ secure whatsapp (all clear): 200 % text in hi - nothing overflows
- ✅ telegram wizard: TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ telegram wizard: TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ telegram wizard: 200 % text in en - nothing overflows
- ✅ telegram wizard: 200 % text in hi - nothing overflows
- ✅ vpn consent (12.1): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ vpn consent (12.1): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ vpn consent (12.1): 200 % text in en - nothing overflows
- ✅ vpn consent (12.1): 200 % text in hi - nothing overflows
- ✅ permissions (all in one place): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ permissions (all in one place): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ permissions (all in one place): 200 % text in en - nothing overflows
- ✅ permissions (all in one place): 200 % text in hi - nothing overflows
- ✅ scam STOP (15.3): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ scam STOP (15.3): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ scam STOP (15.3): 200 % text in en - nothing overflows
- ✅ scam STOP (15.3): 200 % text in hi - nothing overflows
- ✅ recovery kit (15.6): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ recovery kit (15.6): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ recovery kit (15.6): 200 % text in en - nothing overflows
- ✅ recovery kit (15.6): 200 % text in hi - nothing overflows
- ✅ scam help hub (15.x): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ scam help hub (15.x): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ scam help hub (15.x): 200 % text in en - nothing overflows
- ✅ scam help hub (15.x): 200 % text in hi - nothing overflows
- ✅ live scam guard (15.2): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ live scam guard (15.2): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ live scam guard (15.2): 200 % text in en - nothing overflows
- ✅ live scam guard (15.2): 200 % text in hi - nothing overflows
- ✅ drills (15.10): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ drills (15.10): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ drills (15.10): 200 % text in en - nothing overflows
- ✅ drills (15.10): 200 % text in hi - nothing overflows
- ✅ guardian (15.8): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ guardian (15.8): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ guardian (15.8): 200 % text in en - nothing overflows
- ✅ guardian (15.8): 200 % text in hi - nothing overflows
- ✅ guardian auto-alerts (19.2): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ guardian auto-alerts (19.2): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ guardian auto-alerts (19.2): 200 % text in en - nothing overflows
- ✅ guardian auto-alerts (19.2): 200 % text in hi - nothing overflows
- ✅ check a message (14.4): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ check a message (14.4): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ check a message (14.4): 200 % text in en - nothing overflows
- ✅ check a message (14.4): 200 % text in hi - nothing overflows
- ✅ risky app detail (13.8): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ risky app detail (13.8): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ risky app detail (13.8): 200 % text in en - nothing overflows
- ✅ risky app detail (13.8): 200 % text in hi - nothing overflows
- ✅ vpn protection (12.10): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ vpn protection (12.10): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ vpn protection (12.10): 200 % text in en - nothing overflows
- ✅ vpn protection (12.10): 200 % text in hi - nothing overflows
- ✅ fake site (10.11): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ fake site (10.11): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ fake site (10.11): 200 % text in en - nothing overflows
- ✅ fake site (10.11): 200 % text in hi - nothing overflows
- ✅ consent (first start): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ consent (first start): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ consent (first start): 200 % text in en - nothing overflows
- ✅ consent (first start): 200 % text in hi - nothing overflows
- ✅ call guard settings (16.x): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ call guard settings (16.x): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ call guard settings (16.x): 200 % text in en - nothing overflows
- ✅ call guard settings (16.x): 200 % text in hi - nothing overflows
- ✅ call shield settings (21.11): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ call shield settings (21.11): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ call shield settings (21.11): 200 % text in en - nothing overflows
- ✅ call shield settings (21.11): 200 % text in hi - nothing overflows
- ✅ STOP - digital arrest, call ended (21.10): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ STOP - digital arrest, call ended (21.10): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ STOP - digital arrest, call ended (21.10): 200 % text in en - nothing overflows
- ✅ STOP - digital arrest, call ended (21.10): 200 % text in hi - nothing overflows
- ✅ report a number (16.x): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ report a number (16.x): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ report a number (16.x): 200 % text in en - nothing overflows
- ✅ report a number (16.x): 200 % text in hi - nothing overflows
- ✅ blocked calls (16.x): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ blocked calls (16.x): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ blocked calls (16.x): 200 % text in en - nothing overflows
- ✅ blocked calls (16.x): 200 % text in hi - nothing overflows
- ✅ leftover cleaner (17.x): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ leftover cleaner (17.x): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ leftover cleaner (17.x): 200 % text in en - nothing overflows
- ✅ leftover cleaner (17.x): 200 % text in hi - nothing overflows
- ✅ ad blocking (18.x): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ ad blocking (18.x): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ ad blocking (18.x): 200 % text in en - nothing overflows
- ✅ ad blocking (18.x): 200 % text in hi - nothing overflows
- ✅ blocking stats (18.x): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ blocking stats (18.x): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ blocking stats (18.x): 200 % text in en - nothing overflows
- ✅ blocking stats (18.x): 200 % text in hi - nothing overflows
- ✅ leak check (20.6): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ leak check (20.6): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ leak check (20.6): 200 % text in en - nothing overflows
- ✅ leak check (20.6): 200 % text in hi - nothing overflows
- ✅ QR scanner (20.5, result shown): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ QR scanner (20.5, result shown): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ QR scanner (20.5, result shown): 200 % text in en - nothing overflows
- ✅ QR scanner (20.5, result shown): 200 % text in hi - nothing overflows
- ✅ weekly report (20.7): TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ weekly report (20.7): TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ weekly report (20.7): 200 % text in en - nothing overflows
- ✅ weekly report (20.7): 200 % text in hi - nothing overflows
- ✅ who can access my phone: TalkBack labels, 48 dp touch targets, readable contrast (dark)
- ✅ who can access my phone: TalkBack labels, 48 dp touch targets, readable contrast (light)
- ✅ who can access my phone: 200 % text in en - nothing overflows
- ✅ who can access my phone: 200 % text in hi - nothing overflows

</details>

<details><summary><b>app_gate_test.dart</b> - 11 passed</summary>

- ✅ 2.4 cold start without a saved session shows login
- ✅ 2.4 cold start WITH a saved session goes straight to the dashboard
- ✅ 2.4 logging in moves from login to the dashboard
- ✅ 2.4 logging out returns to login and forgets the session
- ✅ 7.11 server rejects the token (account deleted) -> back to login, session forgotten
- ✅ a wrong password (401 on login) is NOT treated as an expired session
- ✅ 9.4 privacy notice before the dashboard first login: notice first; Agree -> dashboard, remembered
- ✅ 9.4 privacy notice before the dashboard declining logs out
- ✅ 9.4 privacy notice before the dashboard privacy policy link opens the https page
- ✅ 9.4 Delete my account: confirm -> DELETE /me -> login screen, session gone
- ✅ 2.4 app uses Material 3 with the brand colour

</details>

<details><summary><b>app_guard_test.dart</b> - 5 passed</summary>

- ✅ shows who can install apps, apps without internet with the reason, blocked files with the details
- ✅ allow internet and put back need a confirm
- ✅ switching a protection off asks first, then saves it
- ✅ empty: says nothing is blocked
- ✅ search finds the screen by everyday words

</details>

<details><summary><b>background_session_test.dart</b> - 4 passed</summary>

- ✅ logged in: a separate background session + API address are handed over once
- ✅ a new trusted site is passed on without asking for another session
- ✅ logged out: the background copy is cleared
- ✅ the fast loop keeps it in sync

</details>

<details><summary><b>blocking_screen_test.dart</b> - 9 passed</summary>

- ✅ a build without --dart-define is the Play build (no ad blocking)
- ✅ Play build: no ads switch at all, trackers + malware switch live
- ✅ website build: ads switch shown and works
- ✅ even a web screen shows no ads switch when the native side says the build has none
- ✅ pause 5 min and resume
- ✅ allow an app, "this app broke", allow a site, remove again
- ✅ update now reports the result
- ✅ stats: totals, estimate label, per type, per app, top sites, day filter
- ✅ VPN screen links to blocking with the right title

</details>

<details><summary><b>blocked_site_test.dart</b> - 4 passed</summary>

- ✅ blocked fake bank site -> full warning page naming the brand and the real site, shown once
- ✅ blocked scam site without a brand -> red alert, not a broken-looking page
- ✅ nothing blocked -> nothing shown
- ✅ history button shows the open-threat count from /threats/summary

</details>

<details><summary><b>auth_flow_test.dart</b> - 11 passed</summary>

- ✅ sign-up: confirm password must match; live hint; show/hide toggle
- ✅ login (existing account) has no confirm field
- ✅ invalid email is caught before anything is sent
- ✅ sign-up: live strength hint and the password rules
- ✅ new account: verification email, no sign-in until the link is opened
- ✅ verified sign-in goes straight to the server sign-in
- ✅ unverified existing account is sent to the verify screen, not signed in
- ✅ Continue with Google signs in; not set up -> plain message
- ✅ wrong password and too many attempts show plain messages
- ✅ forgot password: needs the email, then sends the reset link
- ✅ without Firebase (tests / debug device test) the direct server sign-in is used

</details>

<details><summary><b>block_detail_test.dart</b> - 6 passed</summary>

- ✅ an app's page: every blocked address with count, first / last time and the reason
- ✅ statistics: tap an app -> its page; latest blocks with the time
- ✅ older blocks (before exact times were kept) show their days, and the counts match the list
- ✅ statistics also show everything else FraudShield stopped, with counts
- ✅ a failed load says so instead of spinning for ever (device 2026-12-03)
- ✅ timeline: every block newest first, filter by type

</details>

<details><summary><b>call_forward_parser_test.dart</b> - 46 passed, 1 skipped</summary>

- ✅ fixture rows [synthetic] generic *#21# "Voice call forwarding: Active. Forwarded to +919876543210" -> ACTIVE
- ✅ fixture rows [synthetic] generic *#21# "Forwarded to 9876543210" -> ACTIVE
- ✅ fixture rows [synthetic] generic *#21# "Call forward unconditional: registered and active, number +14155552671" -> ACTIVE
- ✅ fixture rows [synthetic] generic *#67# "Divert on busy: Active +447911123456" -> ACTIVE
- ✅ fixture rows [synthetic] generic *#62# "Forward when unreachable: Forwarded to 8000123456, delay 20s" -> ACTIVE
- ✅ fixture rows [synthetic] generic *#21# "Call forwarding is not active" -> INACTIVE
- ✅ fixture rows [synthetic] generic *#21# "Unconditional forwarding: Not forwarded" -> INACTIVE
- ✅ fixture rows [synthetic] generic *#21# "Not forwarded to 9876543210" -> INACTIVE
- ✅ fixture rows [synthetic] generic *#61# "The service was disabled" -> INACTIVE
- ✅ fixture rows [synthetic] generic *#62# "Service not provisioned" -> INACTIVE
- ✅ fixture rows [synthetic] generic *#21# "Forwarding is OFF" -> INACTIVE
- ✅ fixture rows [synthetic] generic *#67# "Call forwarding: Deactivated" -> INACTIVE
- ✅ fixture rows [synthetic] generic *#21# "Connection problem or invalid MMI code." -> UNKNOWN
- ✅ fixture rows [synthetic] generic *#21# "Your request is being processed" -> UNKNOWN
- ✅ fixture rows [synthetic] generic *#21# "Please try again later" -> UNKNOWN
- ✅ fixture rows [synthetic] generic *#21# "" -> UNKNOWN
- ✅ fixture rows [synthetic] generic *#21# "Forwarded to +91-98765-43210" -> ACTIVE
- ✅ fixture rows [synthetic] generic *#21# "Divert all calls +91 98765 43210" -> ACTIVE
- ✅ fixture rows [synthetic] generic *#61# "Call forwarding active to +91 98765 43210" -> ACTIVE
- ✅ fixture rows [synthetic] generic *#21# "कॉल फॉरवर्डिंग सक्रिय है: +91 98765 43210" -> ACTIVE
- ✅ fixture rows [synthetic] generic *#21# "कॉल फॉरवर्डिंग निष्क्रिय है" -> INACTIVE
- ✅ fixture rows [synthetic] generic *#67# "कॉल फॉरवर्डिंग सक्रिय नहीं है" -> INACTIVE
- ✅ fixture rows [synthetic] generic *#62# "Call forwarding बंद है" -> INACTIVE
- ✅ fixture rows [emulator] android13-emulator *#21# "Call forwarding
" -> UNKNOWN
- ✅ fixture rows [emulator] android13-emulator *#21# "Call forwarding
" -> UNKNOWN
- ✅ fixture rows [emulator] android13-emulator *#67# "Call forwarding
" -> UNKNOWN
- ✅ fixture rows [emulator] android13-emulator *#61# "Call forwarding
" -> UNKNOWN
- ✅ fixture rows [emulator] android13-emulator *#62# "Call forwarding
" -> UNKNOWN
- ✅ fixture rows [real] Vi *#21# "Call forwarding
Voice: Not forwarded
" -> INACTIVE
- ✅ fixture rows [real] Vi *#67# "Call forwarding
Voice: Not forwarded
Data: Not forwarded
FAX: Not forwarded
SMS: Not forwarded
Sync: Not forwarded
Async: Not forwarded
Packet: Not forwarded
PAD: Not forwarded
" -> INACTIVE
- ✅ fixture rows [real] Vi *#61# "Call forwarding
Voice: Not forwarded
Data: Not forwarded
FAX: Not forwarded
SMS: Not forwarded
Sync: Not forwarded
Async: Not forwarded
Packet: Not forwarded
PAD: Not forwarded
" -> INACTIVE
- ✅ fixture rows [real] Vi *#62# "Call forwarding
Voice: Not forwarded
Data: Not forwarded
FAX: Not forwarded
SMS: Not forwarded
Sync: Not forwarded
Async: Not forwarded
Packet: Not forwarded
PAD: Not forwarded
" -> INACTIVE
- ✅ fixture rows [real] Vi *#21# "कॉल आगे भेजना
Voice: अग्रेषित नहीं किया गया
डेटा: अग्रेषित नहीं किया गया
फ़ैक्स: अग्रेषित नहीं किया गया
एसएमएस: अग्रेषित नहीं किया गया
समन्वयन: अग्रेषित नहीं किया गया
Async: अग्रेषित नहीं किया गया
पैकेट: अग्रेषित नहीं किया गया
PAD: अग्रेषित नहीं किया गया
" -> INACTIVE
- ✅ fixture rows [real] Vi *#67# "कॉल आगे भेजना
Voice: अग्रेषित नहीं किया गया
डेटा: अग्रेषित नहीं किया गया
फ़ैक्स: अग्रेषित नहीं किया गया
एसएमएस: अग्रेषित नहीं किया गया
समन्वयन: अग्रेषित नहीं किया गया
Async: अग्रेषित नहीं किया गया
पैकेट: अग्रेषित नहीं किया गया
PAD: अग्रेषित नहीं किया गया
" -> INACTIVE
- ✅ fixture rows [real] Vi *#61# "कॉल आगे भेजना
Voice: अग्रेषित नहीं किया गया
डेटा: अग्रेषित नहीं किया गया
फ़ैक्स: अग्रेषित नहीं किया गया
एसएमएस: अग्रेषित नहीं किया गया
समन्वयन: अग्रेषित नहीं किया गया
Async: अग्रेषित नहीं किया गया
पैकेट: अग्रेषित नहीं किया गया
PAD: अग्रेषित नहीं किया गया
" -> INACTIVE
- ✅ fixture rows [real] Vi *#62# "कॉल आगे भेजना
Voice: अग्रेषित नहीं किया गया
डेटा: अग्रेषित नहीं किया गया
फ़ैक्स: अग्रेषित नहीं किया गया
एसएमएस: अग्रेषित नहीं किया गया
समन्वयन: अग्रेषित नहीं किया गया
Async: अग्रेषित नहीं किया गया
पैकेट: अग्रेषित नहीं किया गया
PAD: अग्रेषित नहीं किया गया
" -> INACTIVE
- ✅ fixture rows [synthetic] android-template *#21# "Call forwarding
Voice: +999999999999
Data: Not forwarded
FAX: Not forwarded
SMS: Not forwarded
Sync: Not forwarded
Async: Not forwarded
Packet: Not forwarded
PAD: Not forwarded
" -> ACTIVE
- ✅ fixture rows [synthetic] android-template *#61# "Call forwarding
Voice: +999999999999 after 20 seconds
Data: Not forwarded
FAX: Not forwarded
SMS: Not forwarded
Sync: Not forwarded
Async: Not forwarded
Packet: Not forwarded
PAD: Not forwarded
" -> ACTIVE
- ✅ fixture rows [synthetic] android-template *#67# "कॉल आगे भेजना
Voice: +999999999999
डेटा: अग्रेषित नहीं किया गया
फ़ैक्स: अग्रेषित नहीं किया गया
एसएमएस: अग्रेषित नहीं किया गया
" -> ACTIVE
- ✅ fixture rows [real] Vi *#21# "Call forwarding
Voice: Not forwarded
Data: Not forwarded
FAX: Not forwarded
SMS: Not forwarded
Sync: Not forwarded
Async: Not forwarded
Packet: Not forwarded
PAD: Not forwarded
" -> INACTIVE
- ✅ fixture is well formed
- ✅ 3.4.5 Hindi, mixed language and spaced +91 numbers are covered
- ⏭ 3.4 gate: at least 10 REAL carrier texts (Jio / Airtel / Vi / BSNL)
- ✅ emulator captures: the bare Android reply is never read as OFF
- ✅ masking for captures phone numbers become 9s, format kept
- ✅ masking for captures short numbers (delays, codes) are kept
- ✅ masking for captures masked text still classifies the same

</details>

<details><summary><b>carrier_classifier_test.dart</b> - 25 passed</summary>

- ✅ 3.4 built-in rules on the sample corpus "Voice call forwarding: Active. Forwarded to +919876543210" -> CarrierState.active
- ✅ 3.4 built-in rules on the sample corpus "Forwarded to 9876543210" -> CarrierState.active
- ✅ 3.4 built-in rules on the sample corpus "Call forward unconditional: registered and active, number +14155552671" -> CarrierState.active
- ✅ 3.4 built-in rules on the sample corpus "Divert on busy: Active +447911123456" -> CarrierState.active
- ✅ 3.4 built-in rules on the sample corpus "Forward when unreachable: Forwarded to 8000123456, delay 20s" -> CarrierState.active
- ✅ 3.4 built-in rules on the sample corpus "Call forwarding is not active" -> CarrierState.inactive
- ✅ 3.4 built-in rules on the sample corpus "Unconditional forwarding: Not forwarded" -> CarrierState.inactive
- ✅ 3.4 built-in rules on the sample corpus "Not forwarded to 9876543210" -> CarrierState.inactive
- ✅ 3.4 built-in rules on the sample corpus "The service was disabled" -> CarrierState.inactive
- ✅ 3.4 built-in rules on the sample corpus "Service not provisioned" -> CarrierState.inactive
- ✅ 3.4 built-in rules on the sample corpus "Forwarding is OFF" -> CarrierState.inactive
- ✅ 3.4 built-in rules on the sample corpus "Call forwarding: Deactivated" -> CarrierState.inactive
- ✅ 3.4 built-in rules on the sample corpus "Connection problem or invalid MMI code." -> CarrierState.unknown
- ✅ 3.4 built-in rules on the sample corpus "Your request is being processed" -> CarrierState.unknown
- ✅ 3.4 built-in rules on the sample corpus "Please try again later" -> CarrierState.unknown
- ✅ 3.4 built-in rules on the sample corpus "" -> CarrierState.unknown
- ✅ 3.4 built-in rules on the sample corpus corpus has at least 12 samples
- ✅ 3.4 built-in rules on the sample corpus all 9 built-in rules compile (inline (?i) translated)
- ✅ classifier behaviour lower priority number wins regardless of list order
- ✅ classifier behaviour null / blank is unknown
- ✅ classifier behaviour broken, oversized and unknown-kind rules are skipped, not fatal
- ✅ classifier behaviour rules without (?i) stay case-sensitive
- ✅ classifier behaviour only the first 500 characters are examined
- ✅ classifier behaviour kind is case-insensitive
- ✅ CarrierConfig parses the backend JSON shape

</details>

<details><summary><b>call_guard_test.dart</b> - 9 passed</summary>

- ✅ 16.6: role not held -> Allow asks Android for the call-screening role
- ✅ 16.6: Android below 10 gets a clear message, no modes, reporting still works
- ✅ 16.8: each mode is set; mode 4 only after the warning is confirmed
- ✅ 16.8: allow-list manager adds, rejects junk, removes
- ✅ 16.10: rejected call listed; Not spam moves the number to the allow list, nothing sent
- ✅ 16.10: empty log
- ✅ 16.5 / 16.12: report sends canonical number + category; Chakshu copies and opens the verified URL
- ✅ 16.5: 1600 numbers are refused on the phone; server 422 / 429 shown plainly
- ✅ tile: off -> on text; a tapped call notification opens the log

</details>

<details><summary><b>call_shield_test.dart</b> - 5 passed</summary>

- ✅ settings: defaults as approved, each rule switches, missing permissions said plainly
- ✅ STOP variants: digital arrest and "FraudShield ended the call"
- ✅ CALL_CUT event from Call Shield opens the matching STOP screen
- ✅ owner choice: the STOP warning after a cut is silent by default, spoken only when switched on, hidden when off
- ✅ STOP variant for Gallery / Files during a call

</details>

<details><summary><b>check_message_test.dart</b> - 4 passed</summary>

- ✅ scam with a fake-Flipkart link: message AND link verdict in one place; text not sent
- ✅ cloud check never fires without the tap; consent first, then merged result
- ✅ a real OTP message is safe
- ✅ 14.4: a shared whole message opens "Check a message" with its verdict

</details>

<details><summary><b>emergency_contact_test.dart</b> - 5 passed</summary>

- ✅ mobile numbers are normalised; anything else is refused
- ✅ Settings: save, show and remove the contact; invalid input is refused
- ✅ critical alert + saved contact: "Tell Papa" opens the SMS app with number and alert
- ✅ if the contact cannot be read, the critical alert still shows (just without the button)
- ✅ no button for a non-critical alert, or when no contact is saved

</details>

<details><summary><b>fake_site_screen_test.dart</b> - 5 passed</summary>

- ✅ letters that differ are marked
- ✅ fromScan needs a brand and an https official address
- ✅ shows both addresses and the reasons; Go to real site opens the official URL
- ✅ Report: wrong warning goes to the server, cyber crime opens the portal; Close closes
- ✅ a scanned fake-brand link opens this screen from the dashboard

</details>

<details><summary><b>file_scan_test.dart</b> - 5 passed</summary>

- ✅ a new file is scanned, flags are sent and the path is not
- ✅ file found offline waits and is checked when the server answers again
- ✅ SAFE file gives no alert
- ✅ without All-files access nothing is scanned
- ✅ Delete file only asks; the file is removed after the second confirmation

</details>

<details><summary><b>dashboard_test.dart</b> - 23 passed</summary>

- ✅ 7.10 / 2.6 every permission in one place home shows ONE summary card with the count, not a card per permission
- ✅ 7.10 / 2.6 every permission in one place the permissions page lists every missing permission with a plain reason
- ✅ 7.10 / 2.6 every permission in one place each Allow button opens that permission (the exact Settings page / dialog)
- ✅ 7.10 / 2.6 every permission in one place coming back from Settings shows the new state at once (page and home card)
- ✅ VPN running but Private DNS on: home tile warns and the shield does not count
- ✅ 8.10 offline / server unreachable a failed check shows a calm banner and "tap to retry" instead of ERROR
- ✅ 2.5 status tiles link/file protection tiles follow the granted permissions
- ✅ 2.5 status tiles engine status is shown on the tiles and updates live
- ✅ 2.5 status tiles tapping the forwarding tile re-runs the carrier check
- ✅ 2.5 status tiles 3.6 UNAVAILABLE forwarding offers "Check manually" which opens the dialer with *#21#
- ✅ 2.5 status tiles UNKNOWN shows what the carrier actually said
- ✅ 2.5 status tiles a very long carrier answer is shortened on the tile
- ✅ 2.5 status tiles UNKNOWN also offers the manual check; ACTIVE / OFF do not
- ✅ 2.5 status tiles logout button clears the session and calls onLogout
- ✅ 2.8 blocking alert popups two alerts at once show one after another, in order
- ✅ 2.8 blocking alert popups CRITICAL cannot be dismissed by tapping outside; only by its button
- ✅ 2.8 blocking alert popups non-critical alert can be dismissed by tapping outside
- ✅ 2.8 blocking alert popups an action button closes the popup and then runs its action
- ✅ 2.8 blocking alert popups WhatsApp alert offers "Secure account" which opens the wizard
- ✅ 2.8 blocking alert popups three queued alerts are all shown eventually
- ✅ navigation SMS forwarding tile opens the guidance screen (3.8)
- ✅ navigation "Apps that can read my SMS" tile opens the audit (3.7)
- ✅ navigation history icon opens threat history

</details>

<details><summary><b>forwarding_engine_test.dart</b> - 28 passed</summary>

- ✅ 3.4 capturing carrier replies for the fixture file asks all four codes even when the first is ACTIVE, masks numbers, sends nothing
- ✅ 3.3 querying the carrier asks all four forwarding codes, in order, when nothing is forwarded -> OFF
- ✅ 3.3 querying the carrier forwarding on the FIRST code -> ACTIVE, alert, one backend report, native notification
- ✅ 3.3 querying the carrier forwarding only "when not answered" (3rd code) is still found
- ✅ 3.3 querying the carrier answer we cannot understand -> UNKNOWN, no alert
- ✅ 3.3 querying the carrier the unrecognised carrier wording is kept so it can be shown (and never sent to the backend)
- ✅ 3.3 querying the carrier unrecognised answer is cleared by the next successful check
- ✅ 3.3 querying the carrier one unknown + rest inactive stays UNKNOWN (cannot confirm OFF)
- ✅ 3.3 bare "Call forwarding" reply + Android forwarding flag bare reply, flag ON -> ACTIVE, alert and report
- ✅ 3.3 bare "Call forwarding" reply + Android forwarding flag bare reply, flag false -> UNKNOWN, never OFF (the network may still forward)
- ✅ 3.3 bare "Call forwarding" reply + Android forwarding flag bare reply, flag null -> UNKNOWN, never OFF (the network may still forward)
- ✅ 3.3 bare "Call forwarding" reply + Android forwarding flag flag ON wins over "not active" texts (unconditional forwarding set by another app or the network)
- ✅ 3.3 bare "Call forwarding" reply + Android forwarding flag flag ON still reported when the carrier cannot be asked (no CALL_PHONE)
- ✅ 3.3 bare "Call forwarding" reply + Android forwarding flag clear text still decides when the flag is OFF
- ✅ 3.3 bare "Call forwarding" reply + Android forwarding flag capture rows include the flag
- ✅ 3.6 cannot query -> UNAVAILABLE + manual fallback NO_PERMISSION -> UNAVAILABLE after a single attempt
- ✅ 3.6 cannot query -> UNAVAILABLE + manual fallback UNSUPPORTED -> UNAVAILABLE after a single attempt
- ✅ 3.6 cannot query -> UNAVAILABLE + manual fallback ERROR:2 -> UNAVAILABLE after a single attempt
- ✅ 3.6 cannot query -> UNAVAILABLE + manual fallback native exception -> UNAVAILABLE, no crash
- ✅ 3.6 cannot query -> UNAVAILABLE + manual fallback dialForwardingCheck opens the dialer with *#21#
- ✅ 3.5 one-tap disable "Turn OFF forwarding" runs ##002#, re-checks, and the status becomes OFF
- ✅ 3.5 one-tap disable if the carrier refuses to turn it off, the status stays ACTIVE and the user is alerted again
- ✅ 3.2 server rules (3.4 mechanism) server rules replace the built-in ones: wording the built-in rules do not know becomes ACTIVE
- ✅ 3.2 server rules (3.4 mechanism) second check sends If-None-Match with the version and keeps rules on 304
- ✅ 3.2 server rules (3.4 mechanism) server down -> built-in rules still work
- ✅ 3.2 server rules (3.4 mechanism) server sends an empty rule list -> ignored, built-in rules kept
- ✅ a failing backend report does not hide the alert from the user
- ✅ looksForwarded (old API) agrees with the classifier

</details>

<details><summary><b>l10n_test.dart</b> - 5 passed</summary>

- ✅ every English text has a Hindi translation (no key missing, none left empty)
- ✅ choosing हिन्दी in Settings switches the whole app at once, and it is remembered
- ✅ saved choice maps to a locale; "phone default" follows the phone
- ✅ protection alerts follow the chosen language (forwarding ON in Hindi)
- ✅ error messages come in Hindi too

</details>

<details><summary><b>inbox_search_qr_test.dart</b> - 9 passed</summary>

- ✅ QR from a picture a picture with a website QR is checked like a scan
- ✅ QR from a picture a picture without a QR says so; cancelling the picker does nothing
- ✅ notification inbox the kind is read from FraudShield's own words
- ✅ notification inbox device 2026-11-30: the real OnePlus inbox gets the right explanation
- ✅ notification inbox the saved kind decides the explanation
- ✅ notification inbox tap shows the full notification, why and what to do; Remove deletes it
- ✅ notification inbox empty: a calm message
- ✅ search typical words find the right page first (English and Hindi)
- ✅ search typing filters, tapping opens the page

</details>

<details><summary><b>guardian_auto_test.dart</b> - 1 passed</summary>

- ✅ protected person makes a code; guardian enters it; both see the link; remove works

</details>

<details><summary><b>leak_check_test.dart</b> - 5 passed</summary>

- ✅ only the first 5 hash characters are sent, the rest is matched on the phone
- ✅ not in the list (or only a padding row) = 0; offline / server error = null (never a false "leaked")
- ✅ sign-up a leaked password is refused before any account is created
- ✅ sign-up offline leak check never blocks sign-up
- ✅ tool screen: leaked password shown; no email-breach check (dropped: paid API)

</details>

<details><summary><b>leftover_screen_test.dart</b> - 6 passed</summary>

- ✅ safe defaults: installers + cache ticked, photos and documents not; settings check shown
- ✅ nothing is removed without the confirm; then exactly the ticked items
- ✅ overview: removed apps, orphan folders, old installers classified; flagged list passed
- ✅ without file access: asks for it and scans nothing
- ✅ Hindi
- ✅ dashboard tile shows the count; a tapped notification opens that app

</details>

<details><summary><b>link_scan_test.dart</b> - 16 passed</summary>

- ✅ 4.7 verdicts SAFE gives no alert
- ✅ 4.7 verdicts SUSPICIOUS gives a MEDIUM alert
- ✅ 4.7 verdicts MALICIOUS gives a CRITICAL alert and a native notification
- ✅ 4.7 verdicts same link twice gives one API call
- ✅ 4.7 verdicts at most 3 scans run at once
- ✅ 4.7 verdicts one failing event does not drop the others in runFast
- ✅ 4.8 share shared link is scanned and a SAFE answer is still shown
- ✅ 4.8 share shared dangerous link shows CRITICAL
- ✅ 4.8 share text without a link says so
- ✅ 4.9 toggles and trusted domains disabled app: links ignored
- ✅ 4.9 toggles and trusted domains trusted domain and its sub-domains are not scanned
- ✅ 4.9 toggles and trusted domains settings survive a new store instance
- ✅ 4.9 toggles and trusted domains normaliseDomain
- ✅ 4.10 offline queue link captured offline is scanned when the network is back
- ✅ 4.10 offline queue queue keeps at most 100 links and ignores duplicates
- ✅ 4.10 offline queue link disabled while queued is dropped, not stuck

</details>

<details><summary><b>message_rules_test.dart</b> - 4 passed</summary>

- ✅ every scam sample is explained by the right rule and scores at least suspicious (≥40 samples with the genuine ones)
- ✅ real OTP, bank, delivery and personal messages stay safe
- ✅ bank message from a personal mobile number is suspicious
- ✅ 14.10: false-positive rate < 2 % on all genuine messages of the corpus; catch rate printed

</details>

<details><summary><b>msg_text_check_test.dart</b> - 1 passed</summary>

- ✅ scam-message alerts get their own kind (tag first, words as fallback)

</details>

<details><summary><b>login_screen_test.dart</b> - 8 passed</summary>

- ✅ 2.3 successful login calls onDone
- ✅ 2.3 wrong password shows "Wrong email or password"
- ✅ 2.3 register with used email shows "Email already registered"
- ✅ 2.3 validation error (400) shows the server message
- ✅ 2.3 / 8.10 server unreachable: plain "no internet" message
- ✅ 2.3 / 8.10 server error (5xx): plain "server problem" message, no raw code
- ✅ 8.1 / 8.10 too many login attempts (429): wait message
- ✅ 2.3 error clears and button re-enables after a failed attempt

</details>

<details><summary><b>phone_access_test.dart</b> - 2 passed</summary>

- ✅ OTP reader + remote app first, block internet in one tap, exact remove page per access
- ✅ nobody has access: says so plainly

</details>

<details><summary><b>permissions_vendor_test.dart</b> - 2 passed</summary>

- ✅ Xiaomi battery: not "needs your OK", explains why, confirm once -> on and counted
- ✅ a phone where Android itself reports the battery exemption needs no confirmation

</details>

<details><summary><b>pinning_test.dart</b> - 2 passed</summary>

- ✅ pinned only in release builds over https, and only until the fail-safe date
- ✅ the four roots: Let's Encrypt X1 + X2, ZeroSSL USERTrust RSA + ECC; Dart copy == asset

</details>

<details><summary><b>protection_engine_test.dart</b> - 3 passed</summary>

- ✅ popup reasons: repeats and a shorter copy of a longer reason are shown once
- ✅ detects forwarded response
- ✅ detects not forwarded response

</details>

<details><summary><b>permissions_allow_all_test.dart</b> - 4 passed</summary>

- ✅ one tap: pop-ups together, then each setting opens by itself, maker settings confirmed with one Yes
- ✅ unticked items are skipped
- ✅ order: required before optional, pop-ups before pages
- ✅ no button when everything is on

</details>

<details><summary><b>push_test.dart</b> - 3 passed</summary>

- ✅ the push token is sent with the device check-in
- ✅ no push available (no Firebase / no Play services): check-in works, no token field
- ✅ a takeover push while the app is open becomes a CRITICAL in-app alert

</details>

<details><summary><b>risky_apps_test.dart</b> - 20 passed</summary>

- ✅ engine offline: the last result is shown (still-installed apps only) and retried when online
- ✅ engine offline with nothing saved yet: honest error, not an empty "all safe"
- ✅ engine sends deviceId and selfLaunchCount; calm apps are sent too (13.x privacy + fake-app checks)
- ✅ engine risky list is sorted by score, SAFE left out, status counts MALICIOUS
- ✅ engine one popup per bad app, not on every hourly check
- ✅ engine ignored app disappears and stays hidden until its risk goes up
- ✅ engine un-ignore brings it back
- ✅ engine uninstall opens the system dialog and re-checks apps when the user comes back
- ✅ engine server failure shows ERROR
- ✅ 6.1 opt-in labels OFF by default: Ignore and Uninstall send nothing
- ✅ 6.1 opt-in labels opted in: Ignore = BENIGN with only the score signals
- ✅ 6.1 opt-in labels opted in: a real uninstall = ABUSIVE, pressing Cancel sends nothing
- ✅ 6.1 opt-in labels a failing label upload never breaks Ignore
- ✅ screen lists every flagged app with its reasons, highest first
- ✅ screen Ignore removes the row
- ✅ screen a mistaken Ignore can be undone from "Ignored apps"
- ✅ screen Uninstall asks Android for exactly that package
- ✅ screen opt-in switch is OFF by default and saves the choice
- ✅ screen empty state
- ✅ screen error state

</details>

<details><summary><b>qr_weekly_test.dart</b> - 7 passed</summary>

- ✅ 20.5 QR scanner UPI QR -> UPI check runs by itself with the scanned payload
- ✅ 20.5 QR scanner website QR -> link check, fake brand + real site shown, nothing opened
- ✅ 20.5 QR scanner plain text QR -> explained, nothing sent
- ✅ 20.5 QR scanner "Scan QR" on the UPI check fills the field and checks
- ✅ 20.7 weekly report counts only the last 7 days; each source on its own
- ✅ 20.7 weekly report screen: plain sentences, offline threats said honestly, fix-permissions button
- ✅ 20.7 weekly report quiet week with everything on

</details>

<details><summary><b>review_fixes_test.dart</b> - 4 passed</summary>

- ✅ 20.5: a QR for another app / setting is a "do not open" warning, not plain text
- ✅ 20.5: an over-long "payment" QR is called suspicious and never sent
- ✅ 20.7: distinct sites, malware counted, "at least" when the 50-entry list is full
- ✅ 21: message-based digital-arrest warnings open the digital-arrest STOP variant

</details>

<details><summary><b>safety_test.dart</b> - 15 passed</summary>

- ✅ 15.3 STOP screen plain steps, speaks on open, 1930 one tap
- ✅ 15.3 STOP screen no voice for the language -> says so, never blocks
- ✅ 15.3 STOP screen 15.8 guardian: one tap call / message, user sends
- ✅ 15.2 LIVE_SCAM event from the native guard opens the STOP screen
- ✅ 15.6 recovery kit golden-hour clock, checklist kept, 1930 + portal, bank block numbers from the verified list
- ✅ 15.6 recovery kit evidence stays on the phone until the user shares it
- ✅ 15.6 recovery kit block numbers: banks only, fraud lines first, no SMS-only or outgoing-call numbers
- ✅ 15.8 guardian screen invalid number refused, valid saved, remove switches it off
- ✅ 15.10 drills 5 scenarios, every step has exactly one safe choice
- ✅ 15.10 drills play a drill, score saved locally
- ✅ 15.5 / 15.7 UPI check + report QR text is sent as qrPayload; bad verdict offers Report (type UPI)
- ✅ 15.5 / 15.7 UPI check + report others reported it too: the answer says so (status from the report reply itself)
- ✅ 15.5 / 15.7 UPI check + report plain UPI ID is sent as vpa; safe has no report button
- ✅ 15.9 fake customer-care number shows the real ones
- ✅ 15.2 guard opt-in: switch asks for the phone permissions and turns the guard on

</details>

<details><summary><b>sms_operator_test.dart</b> - 6 passed</summary>

- ✅ each service is judged on its own: one forwarded line = ON, and it says which
- ✅ all clear: green, every service listed, no turn-off button
- ✅ SMS forwarded: red, says SMS, one tap (after a warning) turns it off and re-checks
- ✅ network refuses the TURN-OFF (Vi on 4G): user is told exactly what to do, incl. the operator number
- ✅ network refuses the CHECK: same guidance
- ✅ unreadable answer: honest message + turn-off and dialer fallback still offered

</details>

<details><summary><b>secure_screens_test.dart</b> - 11 passed</summary>

- ✅ Secure WhatsApp now an open takeover threat shows the red banner; Resolve posts and turns it green
- ✅ Secure WhatsApp now no WhatsApp threat: green "no suspicious activity"; other threat types are ignored
- ✅ Secure WhatsApp now a fresh attack puts "log out devices" and "take the account back" first, marked "Do this now"
- ✅ Secure WhatsApp now the checklist is saved on the phone and shown again
- ✅ Secure WhatsApp now Open WhatsApp opens WhatsApp; with only WhatsApp Business installed it opens that
- ✅ Secure WhatsApp now Telegram keeps its step guide
- ✅ Secure WhatsApp now a WhatsApp takeover alert opens "Secure WhatsApp now" from its main button
- ✅ SMS forwarding is actionable apps that can read SMS are listed right here with Review permissions and Uninstall
- ✅ SMS forwarding is actionable no such app: a green all-clear
- ✅ SMS forwarding is actionable operator buttons put *#21# and ##002# in the dialer (never call by themselves)
- ✅ SMS forwarding is actionable without a test hook the dial buttons use the native dialer (dialCode)

</details>

<details><summary><b>sms_screens_test.dart</b> - 10 passed</summary>

- ✅ 3.7 SMS-stealer audit a user-installed app with READ/RECEIVE_SMS appears, flagged, with Uninstall
- ✅ 3.7 SMS-stealer audit notification-listener apps are listed too
- ✅ 3.7 SMS-stealer audit apps without SMS/notification access are NOT listed
- ✅ 3.7 SMS-stealer audit system apps are separate and cannot be uninstalled from here
- ✅ 3.7 SMS-stealer audit Uninstall asks Android to uninstall exactly that package
- ✅ 3.7 SMS-stealer audit lists are sorted by name, case-insensitively
- ✅ 3.7 SMS-stealer audit a failure reading apps shows a message, not a crash
- ✅ 3.7 SMS-stealer audit default loader reads from the native side
- ✅ 3.8 SMS forwarding guidance shows the three checks and the honest limitation
- ✅ 3.8 SMS forwarding guidance the first step opens the SMS audit screen

</details>

<details><summary><b>url_extractor_test.dart</b> - 22 passed</summary>

- ✅ has 20 samples
- ✅ extracts from "go to http://example.com now"
- ✅ extracts from "https://shop.example.com/a?x=1&y=2 ok"
- ✅ extracts from "visit www.example.com today"
- ✅ extracts from "open flipkart.com"
- ✅ extracts from "claim at fleepkart.com/offer"
- ✅ extracts from "click bit.ly/abc123"
- ✅ extracts from "install http://evil.xyz/app.apk"
- ✅ extracts from "See https://example.com/page."
- ✅ extracts from "go www.example.com, or a.example.org!"
- ✅ extracts from "(https://example.com/x)"
- ✅ extracts from "link [www.example.com/a] here"
- ✅ extracts from "अपना खाता देखें http://sbi-kyc.top/login अभी"
- ✅ extracts from "देखें:http://x-offer.click/a"
- ✅ extracts from "http://a.com/1 and https://b.in/2"
- ✅ extracts from "Your OTP is 123456, do not share it"
- ✅ extracts from "mail me at john.smith@example.com please"
- ✅ extracts from "www.example.com and www.example.com"
- ✅ extracts from "HTTPS://EXAMPLE.COM/Path"
- ✅ extracts from "http://192.168.1.5:8080/login"
- ✅ extracts from "try evil-site.xyz:8080/x now"
- ✅ hostOf

</details>

<details><summary><b>threats_screen_test.dart</b> - 7 passed</summary>

- ✅ offline after one online visit: the saved list is shown with a note
- ✅ 2.7 shows threats from the backend
- ✅ menu: history-clear asks first, calls the server once, then reloads the list
- ✅ menu: history-resolve-all asks first, calls the server once, then reloads the list
- ✅ 2.7 empty list shows the safe message
- ✅ 2.7 / 8.10 offline: plain message + Try again, which reloads
- ✅ 2.7 Resolve posts to the backend and reloads the list

</details>

<details><summary><b>why_panel_test.dart</b> - 3 passed</summary>

- ✅ switches between English and Hindi; starts in the app language
- ✅ alert dialog shows the explanation of a flagged link
- ✅ threat history shows it for link threats only

</details>

<details><summary><b>vpn_screens_test.dart</b> - 8 passed</summary>

- ✅ consent explains seen / never seen / sent, then starts the VPN
- ✅ Always-on VPN: "Turn off" explains why it comes back and opens VPN settings, never fakes a stop
- ✅ already-allowed VPN starts without showing the disclosure again
- ✅ problem states explain the fix and open the right settings page
- ✅ privacy options: local-only, DoH, DNS provider
- ✅ Xiaomi-type phones get the keep-on-after-restart guidance (12.9)
- ✅ top apps: sites and data use per app
- ✅ dashboard tile shows the protection state

</details>

### Step 4: Android side (Kotlin) - every test (224 passed, 0 failed, 2 skipped)

<details><summary><b>AccessGuardLogicTest</b> - 5 passed</summary>

- ✅ the_default_sms_app_system_apps_and_fraudshield_are_not_listed
- ✅ only_newly_gained_access_alerts_and_sms_or_screen_control_auto_blocks
- ✅ sms_reader_that_is_not_the_sms_app_is_high_risk
- ✅ factory_preloads_are_recognised_by_the_folder_android_chose
- ✅ remote_control_and_screen_control_are_high_notification_readers_medium

</details>

<details><summary><b>ApkGuardLogicTest</b> - 6 passed</summary>

- ✅ renamedApkAndApkInsideAZipAreCaught_officeFilesAreNot
- ✅ onlyNewSideloadedUserAppsAreBlocked
- ✅ installerExtensions
- ✅ storeInstallsAreNormal_everythingElseIsSideloaded
- ✅ downloadsInProgressWait
- ✅ zipMagic

</details>

<details><summary><b>AppNetworkAnalyzerTest</b> - 4 passed</summary>

- ✅ malware_host_is_always_reported
- ✅ ad_heavy_app_is_flagged
- ✅ normal_app_is_not_flagged
- ✅ canonical_text_matches_the_server

</details>

<details><summary><b>BackgroundPolicyTest</b> - 10 passed</summary>

- ✅ hostOfLinksWithAndWithoutScheme
- ✅ failuresThatAreWorthRetrying
- ✅ appClosedWithSession_scansInBackground
- ✅ messengerTurnedOff_skips
- ✅ lookAlikeIsNotTrusted
- ✅ noSession_queuesSoNothingIsLost
- ✅ safeVerdictStaysQuiet_badOnesAlert
- ✅ appOnScreen_leavesItToTheApp
- ✅ flaggedLinkBlocksItsSite_butNotShortenersOrSharedSites
- ✅ trustedSiteAndSubdomain_skip

</details>

<details><summary><b>BaselineStoreTest</b> - 7 passed</summary>

- ✅ capDropsOldestOnly
- ✅ newFileAfterBaselineIsReturned
- ✅ baselineSurvivesARestart
- ✅ firstRunReturnsNothingEvenWithExistingFiles
- ✅ modifiedFileGetsANewIdAndIsReturned
- ✅ emptyFolderOnFirstRunStillSavesTheBaseline
- ✅ bigLibraryDoesNotPushBaselineOut

</details>

<details><summary><b>BlockChannelTest</b> - 1 passed</summary>

- ✅ everyHandledMethodIsRouted

</details>

<details><summary><b>BlockListTest</b> - 8 passed</summary>

- ✅ lookup_matches_the_name_and_its_parents_only
- ✅ stats_per_app_category_and_top_domains
- ✅ same_hash_as_the_python_builder
- ✅ broken_files_are_refused
- ✅ switches_and_escape_hatches
- ✅ real_list_memory_and_speed
- ✅ play_build_never_blocks_ads_web_build_does
- ✅ stats_include_fake_sites_and_apps_without_internet

</details>

<details><summary><b>BlockPagePolicyTest</b> - 2 passed</summary>

- ✅ backgroundLookups_atMostOncePerMinute_neverHalfAnHour
- ✅ openedOnScreen_pageEveryTime_retriesOfOneOpenMerged

</details>

<details><summary><b>CallCutLogicTest</b> - 17 passed</summary>

- ✅ unknown_video_and_voice_chat_calls_declined_by_default_voice_can_be_switched_off
- ✅ digital_arrest_words_in_three_languages
- ✅ ongoing_chat_app_call_remote_app_hangs_up_unknown_warns_contact
- ✅ messages_only_warn_and_only_from_a_number
- ✅ defaults_cut_otp_and_remote_app_during_unknown_call
- ✅ owner_rules_unknown_cut_saved_contact_warn
- ✅ emergency_helpline_and_short_numbers_are_protected
- ✅ telegram_name_is_saved_only_when_a_contact_has_it
- ✅ call_waiting_is_never_cut
- ✅ saved_contacts_are_never_cut
- ✅ no_call_no_cut
- ✅ notification_helpers
- ✅ whatsapp_video_call_counts_as_ringing
- ✅ telegram_answered_call_is_still_a_call
- ✅ switches_turn_cutting_into_warnings_and_off_means_nothing
- ✅ bank_app_cut_can_be_switched_back_to_warn_only
- ✅ digital_arrest_words_basic

</details>

<details><summary><b>CallGuardEngineTest</b> - 14 passed</summary>

- ✅ scam_list_per_mode
- ✅ unknown_callers_only_cut_in_mode_4
- ✅ short_codes_odd_lengths_and_junk_have_no_canonical_form
- ✅ decision_is_fast
- ✅ user_block_list_wins_in_every_mode
- ✅ built_in_rules_equal_the_server_seed
- ✅ ten_caller_labels
- ✅ known_people_are_never_touched_in_any_mode
- ✅ every_way_of_writing_an_indian_number_is_the_same_number
- ✅ thirty_rule_samples_same_as_server
- ✅ hash_matches_the_server
- ✅ never_blocked_service_codes_and_trai_series
- ✅ foreign_and_odd_numbers_per_mode
- ✅ signed_delta_applies_and_tampering_is_rejected

</details>

<details><summary><b>CertHashTest</b> - 4 passed</summary>

- ✅ noCertsIsNull
- ✅ severalCertsAreCommaSeparatedAndDeduplicated
- ✅ knownSha256Vector
- ✅ capFitsTheServerLimit

</details>

<details><summary><b>ContentFlaggerTest</b> - 12 passed</summary>

- ✅ pdfWithShortJsKey
- ✅ pdfWithLaunch
- ✅ flagsFromAFileOnDisk
- ✅ docxWithoutMacroIsClean
- ✅ pdfWithJavaScript
- ✅ onlyTheFirst64KbAreRead
- ✅ pdfWithOpenAction
- ✅ jsonLikeNameIsNotJavaScript
- ✅ docmWithVbaProjectIsFlagged
- ✅ cleanPdfHasNoFlags
- ✅ plainTextAndEmptyHaveNoFlags
- ✅ oldDocWithVbaStreamIsFlagged

</details>

<details><summary><b>FakeSenderRulesTest</b> - 4 passed</summary>

- ✅ number_and_header_shapes
- ✅ review_fixes_more_scam_wording_and_no_hindi_false_alarms
- ✅ real_registered_headers_and_normal_chats_pass
- ✅ spoofed_bank_sms_from_a_mobile_number_is_flagged

</details>

<details><summary><b>FileScannerTest</b> - 6 passed, 1 skipped</summary>

- ⏭ sha256OfEicarMatchesTheKnownHash
- ✅ deleteRuleRefusesSiblingFolderWithSamePrefix
- ✅ deleteRuleAcceptsFilesInsideTheRoot
- ✅ headerIsFirstEightBytesInHex
- ✅ unfinishedDownloadsAndHiddenFilesAreSkipped
- ✅ deleteRefusesDotDotPaths
- ✅ deleteRuleRefusesTheRootItselfAndSystemPaths

</details>

<details><summary><b>ForwardingCodesTest</b> - 6 passed</summary>

- ✅ phone_app_forwarding_notification_any_maker
- ✅ gsm_forwarding_codes_are_found
- ✅ normal_numbers_status_and_off_codes_are_not_forwarding
- ✅ jio_forwarding_codes_are_found
- ✅ operator_sms_about_forwarding
- ✅ off_codes_clear_the_finding

</details>

<details><summary><b>HealthLogicTest</b> - 5 passed</summary>

- ✅ alert_once_then_again_only_after_a_fix
- ✅ all_working_is_quiet
- ✅ forwarding_reply_is_judged_per_line
- ✅ user_choice_and_fresh_install_are_not_failures
- ✅ each_failure_is_named

</details>

<details><summary><b>InboxStoreTest</b> - 5 passed</summary>

- ✅ weekly_summary_at_most_once_in_six_days
- ✅ the_same_notification_shown_again_is_one_entry_but_new_words_are_new
- ✅ at_most_200_kept
- ✅ newest_first_and_36_hours_kept
- ✅ kind_comes_from_the_tag_then_the_channel

</details>

<details><summary><b>LeftoverRulesTest</b> - 9 passed</summary>

- ✅ groups_and_safe_defaults
- ✅ three_test_apks_are_classified
- ✅ a_folder_with_any_photo_or_document_is_personal
- ✅ sizes
- ✅ settings_residue
- ✅ never_outside_shared_storage_never_another_installed_apps_files
- ✅ folder_names_match_exactly_and_never_on_generic_words
- ✅ known_folders_file_parses
- ✅ orphans_only_for_apps_that_are_not_installed

</details>

<details><summary><b>LinkAlertLogTest</b> - 3 passed</summary>

- ✅ pruneKeepsOnlyTodayAndTheNewest
- ✅ alertNamesTheAppTheTimeAndTheSiteCount
- ✅ sameLinkOncePerDay

</details>

<details><summary><b>MessageClassifierTest</b> - 6 passed</summary>

- ✅ fast_enough_for_a_phone
- ✅ same_probabilities_as_training
- ✅ hindi_and_hinglish_held_out_scams
- ✅ unicode_normalisation_matches_python
- ✅ genuine_messages_stay_safe
- ✅ hindi_hinglish_and_english_scams_and_a_real_otp

</details>

<details><summary><b>MessageTextCheckTest</b> - 4 passed</summary>

- ✅ onlySureScamVerdictsAlert
- ✅ onlyWhenSwitchedOn_andForMessageApps
- ✅ disabledAppsAndHiddenOrShortTextAreIgnored
- ✅ alertTextNamesTheAppAndKind_inBothLanguages

</details>

<details><summary><b>ModelUpdaterTest</b> - 4 passed</summary>

- ✅ tampered_download_does_not_match
- ✅ same_or_older_version_is_never_taken_even_if_signed
- ✅ unsigned_wrongly_signed_or_relabelled_models_are_refused
- ✅ signed_newer_model_is_downloaded

</details>

<details><summary><b>NotifCounterTest</b> - 6 passed</summary>

- ✅ eventsOlderThanOneHourDropOut
- ✅ storedTimestampsAreCappedPerPackage
- ✅ staleKeysAreOnlyCountersOfUninstalledApps
- ✅ packagesAreIndependent
- ✅ twentyFiveInOneHourGiveTwentyFive
- ✅ badStoredValueIsIgnored

</details>

<details><summary><b>PinnedTlsTest</b> - 5 passed</summary>

- ✅ afterTheFailSafeDate_normalTrustAgain
- ✅ debugBuilds_areNotPinned
- ✅ releaseHttpsBeforeTheDate_isPinned
- ✅ sameDateAsTheDartSide
- ✅ switchedOff_isNotPinned

</details>

<details><summary><b>ScamSignalLogicTest</b> - 11 passed</summary>

- ✅ only_real_login_codes_mean_takeover
- ✅ call_plus_screen_sharing_plus_one_more_is_a_warning
- ✅ resend_only_after_half_a_window
- ✅ otp_text_detection_never_needs_the_code_kept
- ✅ signals_after_the_call_count_for_ten_minutes_then_expire
- ✅ without_screen_sharing_three_signals_stay_quiet
- ✅ any_mention_of_otp_counts_for_call_shield
- ✅ short_unknown_call_never_sends
- ✅ ordinary_banking_without_a_call_leaves_no_trace
- ✅ known_caller_or_outgoing_call_records_nothing
- ✅ four_signals_in_the_window_are_critical_once

</details>

<details><summary><b>SelfLaunchRuleTest</b> - 9 passed</summary>

- ✅ repeatedSelfLaunchesAreCountedAndStayingInFrontIsNot
- ✅ appJumpingInFrontOfAnotherAppWithoutATouchIsCounted
- ✅ withoutTouchReportsOnlyScreenOffLaunchesCount
- ✅ appLightingUpTheScreenByItselfIsCounted
- ✅ aTapInThePreviousAppThatOpensTheNextIsUserAction
- ✅ openingFromTheLauncherIsNotASelfLaunch
- ✅ eventsOutOfOrderAreSortedFirst
- ✅ openingFromAppSearchOrReturningFromAPermissionDialogIsNotCounted
- ✅ neutralPackagesAreNeverCounted

</details>

<details><summary><b>SimSwapLogicTest</b> - 7 passed</summary>

- ✅ same_sim_out_and_back_in_is_reported_as_reinserted
- ✅ dual_sim_second_sim_off_or_late_is_not_a_swap
- ✅ a_different_sim_is_critical_once
- ✅ long_no_service_with_wifi_alerts_once
- ✅ first_run_only_remembers
- ✅ flight_mode_on_and_off_is_not_a_reinsert
- ✅ no_wifi_flight_mode_or_unknown_service_never_alert

</details>

<details><summary><b>StorageAccessTest</b> - 5 passed</summary>

- ✅ android8to10AreNoLongerAlwaysGranted
- ✅ grantedNeverOpensSettings
- ✅ userTappingDenyInTheDialogIsNotSentToSettings
- ✅ instantRefusalMeansDontAskAgainSoAppInfoOpens
- ✅ android11to14UseAllFilesAccessOnly

</details>

<details><summary><b>TrackerScanTool</b> - 0 passed, 1 skipped</summary>

- ⏭ scan_real_apks

</details>

<details><summary><b>TrackerScannerTest</b> - 4 passed</summary>

- ✅ several_dex_files_are_combined
- ✅ reads_class_descriptors_only
- ✅ clean_app_has_none_and_lookalike_packages_do_not_match
- ✅ finds_facebook_and_appsflyer_by_name

</details>

<details><summary><b>UrlExtractorTest</b> - 20 passed</summary>

- ✅ t18_uppercaseScheme
- ✅ t13_hindiGluedBefore
- ✅ t19_ipWithPortAndPath
- ✅ t20_bareDomainWithPort
- ✅ t11_inSquareBrackets
- ✅ t08_trailingPeriod
- ✅ t17_duplicatesCollapse
- ✅ t15_noLink
- ✅ t12_hindiAroundLink
- ✅ t14_twoLinks
- ✅ t06_shortener
- ✅ t05_bareDomainWithPath
- ✅ t09_trailingCommaAndBang
- ✅ t16_emailIsNotALink
- ✅ t10_inParentheses
- ✅ t04_bareDomain
- ✅ t03_www
- ✅ t01_http
- ✅ t02_httpsWithQuery
- ✅ t07_apkLink

</details>

<details><summary><b>VpnBypassTest</b> - 4 passed</summary>

- ✅ sideloaded_apps_named_like_a_bank_stay_protected
- ✅ known_bank_apps_count_whatever_installed_them
- ✅ bank_and_upi_apps_skip_the_vpn
- ✅ ordinary_apps_stay_protected

</details>

<details><summary><b>VpnCoreTest</b> - 9 passed</summary>

- ✅ cache_honours_ttl_and_rewrites_the_id
- ✅ nxdomain_and_ttl
- ✅ parses_ipv4_and_ipv6_dns_queries
- ✅ ignores_non_dns_and_broken_packets
- ✅ guard_blocks_listed_domains_and_their_subdomains_and_doh
- ✅ safe_verdicts_expire_after_30_minutes_but_malicious_ones_last_a_day
- ✅ reply_swaps_addresses_and_has_valid_checksums
- ✅ trusted_sites_open_despite_a_bad_verdict_but_never_past_the_scam_list
- ✅ shipped_public_key_is_a_valid_p256_key

</details>

<details><summary><b>WarnSchedulerTest</b> - 2 passed</summary>

- ✅ only_due_entries_and_at_most_three_a_day
- ✅ schedule_is_now_then_one_hour_then_daily

</details>

### Step 5: Live API - one function at a time (33 passed, 0 failed, 0 skipped)

<details><summary><b>api_smoke.py</b> - 33 passed</summary>

- ✅ server health - 200 UP
- ✅ register new account - 200
- ✅ same email twice is refused (409) - 409
- ✅ wrong password is refused (401) - 401
- ✅ login - 200
- ✅ refresh token gives a new session - 200
- ✅ no token -> 401 - 401
- ✅ register device + clone-risk score - 200 {'deviceId': 'fullcheck-device', 'cloneRiskScore': 0, 'reasons': []}
- ✅ device heartbeat - 200
- ✅ safe link -> SAFE - 200 SAFE
- ✅ fake Flipkart link -> MALICIOUS - 200 MALICIOUS 100 Flipkart
- ✅ same bad link twice -> ONE history entry - 1 entries
- ✅ unreadable text -> answered, no crash - 200
- ✅ website-name check (VPN) -> not SAFE - 200 MALICIOUS
- ✅ website-name check (VPN) popular site -> SAFE - 200 SAFE
- ✅ double-extension file invoice.pdf.apk -> MALICIOUS - 200 MALICIOUS DELETE
- ✅ normal photo -> SAFE - 200 SAFE
- ✅ app check answers per app - 200 ['MALICIOUS']
- ✅ phone reports a danger (201) - 201
- ✅ same danger again -> not doubled (200) - 200
- ✅ history count (summary) - 200 open=4
- ✅ mark all resolved - 200 {'resolved': 3}
- ✅ clear history - 200 {'deleted': 3}
- ✅ after clear: only live dangers stay open - 200 open=1
- ✅ download carriers - 200
- ✅ download official-apps - 200
- ✅ download domains - 200
- ✅ download blocklist - 200
- ✅ public page /privacy - 200
- ✅ public page /terms - 200
- ✅ public page /delete-account - 200
- ✅ delete my account - 204
- ✅ deleted account cannot log in - 401

</details>

### Step 6: Phone health check (read-only) (15 passed, 0 failed, 0 skipped)

<details><summary><b>phone_check.sh</b> - 15 passed</summary>

- ✅ app installed - versionName=1.0.0
- ✅ app running - pid 9061
- ✅ website protection (VPN) connected
- ✅ VPN carries only DNS (Play declaration) - no default route
- ✅ notification access (scam message + link check)
- ✅ call screening role (Call Guard)
- ✅ permission POST_NOTIFICATIONS
- ✅ permission READ_PHONE_STATE
- ✅ permission ANSWER_PHONE_CALLS
- ✅ permission READ_CALL_LOG
- ✅ permission READ_CONTACTS
- ✅ display over other apps (block page) - SYSTEM_ALERT_WINDOW: allow; time=+46m46s992ms ago
- ✅ call forwarding is OFF - mCallForwarding=false mCallForwarding=false
- ✅ background forwarding check runs - 12-05 00:29:46.036 I/FraudShield( 9061): forwarding 3-min check: flag=false sims=1 codes=0
- ✅ no app crash in the crash log - 0 crash(es)

</details>

### Step 7: Legal documents (3 passed, 0 failed, 0 skipped)

<details><summary><b>docs</b> - 3 passed</summary>

- ✅ docs/PRIVACY-POLICY.md
- ✅ docs/TERMS-OF-USE.md
- ✅ docs/ACCOUNT-DELETION.md

</details>

