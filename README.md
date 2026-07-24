# Nightwatch Protocol

Lights the shield lamps.

The Arbitrator riot shield and the Ogryn slab shield both carry lamp housings that the game
never switches on. This brings them up automatically in Lights Out and Ventilation Purge
missions, or all the time if you prefer.

Works on other players' shields too, entirely locally - they do not need the mod.

## Settings

| Setting | Default | |
|---|---|---|
| Always on | off | Light the lamps in every mission, not only in darkness |
| Brightness | 12 | Light output in lumens; the vanilla weapon flashlight sits at 12 |
| Beam width | 26 | Outer cone angle in degrees |
| Reach | 30 m | How far your own beam throws |
| Beam haze | 1 | Volumetric scattering, see the note below |
| Lamp colour | white | Red / green / blue |
| Light teammates' shields | on | |
| Brightness, teammates | 12 | Separate, so a squadmate's lamp does not dazzle you |
| Range, teammates | 25 m | Stop lighting a shield beyond this distance |

Other players' shields are always given half your beam reach, since a distant beam is light
pollution rather than illumination.

## Beam haze needs Volumetric Fog Quality on Medium or higher

On **Low**, the game excludes lamps like these from volumetric fog entirely, so the Beam haze
setting will appear to do nothing no matter how high you set it. Raise Volumetric Fog Quality in
the graphics options to see beams in the air. Beams also only show where a level actually has
fog - which the darkness missions generally do.

## Notes

Client-side only. Nothing is sent to the server, and it works whether or not you host.

Lamp positions are worked out from each shield's own shape at runtime rather than hardcoded, so
cosmetic skins place themselves - including ones that did not exist when this was written.

`/nwp_probe` prints what the mod resolved for the shield you are holding. Turn on Debug logging
and include that output if you report a problem.

## Credits

Wobin
