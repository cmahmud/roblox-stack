# Crossing Timbers · Cutwater Walk

The centerline still reads as a brown bridge first. Players can see the red and gold tree masses through the square posts, cross the water into Dyers’ Common, then take either the low apron or the longer climb to the lookout. The highest and lowest bridge decks are eleven studs apart at the main crossing. The high route is a viewpoint, not a paid or time-limited destination.

## What's historical and what's not
[ZephPlayz, March 16 2017, 01:40–01:55](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=100s) links the original place 680750021 and shows an axial, open-railed dark timber crossing with water, bright masses and players. Compare the two images below. The source frame is a timed storyboard cell, not a floor plan.

![[CC-2017-03-16-dsYw2hLUANQ-0100s.png|320]]
![[02 - Crossing Timbers historical bridge player scale.jpg|700]]

We interpreted the red and gold masses as maples. The new route, second crossing, workshop, dye vats, benches, headrace and visitor shelter are original, not a claim about historical map topology or asset rights. The 2018 and 2019 videos reviewed did not themselves link the place. No recorded image, old model, texture, sound, sign or historical script is used in the game.

## Walk and evidence
North of the ferry landing, use the (125, -56) opening. Cross the broad span toward (125, -134). The workshop is off to the right at (144, -142). Continue east to (217, -134), then south to (217, -100.5). Turn west for the stepped timber vista. The way back follows the long descent at X=217, then west along Z=-44.5. A second walk goes directly from Dyers’ Common to the shelter at (191.5, -79.5) via the lower deck X=154.5, Z=-72.5.

- The first Play test used a fixture positioning the avatar near the old north edge, not a walk all the way from the ferry ticket gate. It reached the high lookout through ten successive movement legs for about 299 studs. No claim about a second live passenger.
- The first straight sweep grazed two corners on end caps of the original low trestle at Z=-40.94. The final surveyed path follows the stone lane 0.75 stud farther north. It preserves the same 7.12-stud envelope, then separately checks a narrower inherited garden route. That original corner is not an eight-stud-wide path.
- The v2 local Studio audit reported 1,941 floor samples, 1,294 side spans, zero missing and zero blocked. Eight anchored bench seats exist; physical group seating is not verified. Probes do not certify every jump, weather condition or device.
- geometry_check.py inspects the saved local XML with NumPy, using the adjacent route_audit_v2.luau coordinates as text. Crossing-only solid box check: 276 rectangular bounds, 10,073 lateral slices, 0 collisions. This supplements the engine, it does not emulate gameplay.
- Source order for a fresh Build 02 branch only: crossing.luau → seam_polish.luau → view_polish.luau, then read-only route_audit_v2.luau. The attribution stage was used to bring the initially staged model into agreement with the final source. Do not apply these to the delivered place again.

## Review points
The original camera composition reads from normal play height. The initial view showed a yellow crown protruding onto the upper walk. Final XML: 1,638 anchored parts, crown bound 0.65 stud beyond the outside face of the upper rail; 75 overlapping decorative endpoints retired and five new cloth flags added. Check the amber dye shed in wet and late-day conditions, and observe two live avatars passing the inherited garden shoulder before claiming multiplayer clearance. No game economy, entitlement, Journal award, cloud import or publishing action is part of this stage.

