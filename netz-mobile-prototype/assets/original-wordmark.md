# Original opening wordmark — 12 November 2026

Latest direction: rebuild the animation around the supplied logo, tracing allowed; no badminton/shuttlecock imagery. The earlier rally direction is superseded. Original PNG is unchanged and is used intact for the settled frame. The small white reference informs shape consistency; the full-colour source supplies the actual artwork.

Source: `D:/#Social Media/NET Z Color/ChatGPT Image Sep 11, 2026, 02_54_37 AM.png`

App copy: `C:/Users/admin/OneDrive/Documents/ChatGPT/Net Z Test/netz-mobile-prototype/assets/net-z-original-wordmark.png`

Source/copy SHA256: `8E499A5F0DEB6756672CB4AF68D6B46FE5E7D8CC691B3730A1079F02F4EE530D`.

`lib/brand_contours.dart` holds seven traced silhouette paths (N, E outer, E bar, T, and three Z pieces) used as animation masks around original image pixels. Development-only `tool/trace_brand_contours.py` reproduces them using OpenCV: source 2172×724, min RGB <180 contour mask, external contours >100px area, 0.8 source-pixel polygon simplification. The approximate contour masks do not replace or recolour the source PNG. At rest the original unmasked PNG is used. No image generation or new font is used.

`lib/brand_opening.dart` provides the 3000ms contour/assembly/letter-reveal/light-sweep choreography, soft edge light, native “PLAY. CONNECT. GROW.” copy and final white surface. Skip and 450ms settled reduced-motion mode remain. Original app header/dock and ordinary Net Z copy are unchanged.

Current rendered animation preview: `test/ui-review/opening-signature/net-z-signature-preview.gif`, encoded from 41 Flutter frames. GIF repeats for review; app intro plays once. The older opening-rally preview is superseded and must not be used for current approval.
