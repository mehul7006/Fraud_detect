package com.fraudshield.ml;

import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

/**
 * 14.3: GET /api/v1/config/models/message -> signed meta (version, size, sha256, signature);
 * GET /api/v1/config/models/message/file -> the FSMSG1 model. Authenticated like every /config endpoint; no message
 * text ever comes to the server (the model runs on the phone).
 */
@RestController
@RequestMapping("/api/v1/config/models/message")
public class MessageModelController {
    private final MessageModelService models;

    public MessageModelController(MessageModelService models) { this.models = models; }

    @GetMapping
    public MessageModelService.Meta meta() { return models.meta(); }

    @GetMapping("/file")
    public ResponseEntity<byte[]> file() {
        byte[] b = models.file();
        if (b == null) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "no model published");
        return ResponseEntity.ok().contentType(MediaType.APPLICATION_OCTET_STREAM)
                .cacheControl(CacheControl.noCache().noTransform()).body(b);
    }
}
