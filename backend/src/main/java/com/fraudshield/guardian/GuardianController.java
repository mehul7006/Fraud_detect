package com.fraudshield.guardian;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

/**
 * 19.2: POST /guardians/invite {name} -> {code, expiresAt}; POST /guardians/accept {code} -> link;
 * GET /guardians -> {myGuardians, iProtect}; DELETE /guardians/{id} (either side).
 */
@RestController
@RequestMapping("/api/v1/guardians")
public class GuardianController {
    public record InviteRequest(@NotBlank @Size(max = 40) String name) {}
    public record AcceptRequest(@NotBlank @Size(max = 20) String code) {}

    private final GuardianService guardians;

    public GuardianController(GuardianService guardians) { this.guardians = guardians; }

    @PostMapping("/invite")
    @ResponseStatus(HttpStatus.CREATED)
    public GuardianService.InviteView invite(@AuthenticationPrincipal Long uid, @Valid @RequestBody InviteRequest r) {
        return guardians.invite(uid, r.name());
    }

    @PostMapping("/accept")
    public GuardianService.LinkView accept(@AuthenticationPrincipal Long uid, @Valid @RequestBody AcceptRequest r) {
        return guardians.accept(uid, r.code());
    }

    @GetMapping
    public GuardianService.Links list(@AuthenticationPrincipal Long uid) { return guardians.list(uid); }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(@AuthenticationPrincipal Long uid, @PathVariable Long id) { guardians.remove(uid, id); }
}
