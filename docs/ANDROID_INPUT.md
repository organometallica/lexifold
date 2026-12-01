# Android controls and recovery

| Interaction | Phone and tablet |
| --- | --- |
| Place or edit a letter | Tap a rack tile and a construction cell. Drag from the rack or move an existing draft cube. Drop a draft cube on the rack to return it. |
| Precise drop | The drag preview and cell footprint appear above the finger. The footprint and drop use the same construction-plane picker. |
| Rack order | Slide a rack tile into a new slot, or use Shuffle or Sort. Rack arrangement leaves tile ownership and draw state intact. |
| Camera | Drag empty board space to orbit. Pan with two fingers and pinch to zoom. A second contact cancels a pending tile drag before transferring control to the camera. Use the face-on preset when you need a clearer target. |
| Confirm and cancel | Confirm word commits the preview once. Cancel draft clears uncommitted cubes. |
| Map and tools | Open Board tools on phones. Tablets retain the map and preview beside the board. Use slice arrows or deliberately pick a committed cube. |
| Powers | Tap a Blessing or an acquired Boon to inspect it. Use the visible targeting controls to activate a Blessing. |
| Rewards | Tap to inspect, then select any target and confirm the reward. Swipe the deck horizontally. Use Back from the Exchange to return to the selected card. |

Android Back closes the top dialog or drawer first. It pauses active play and preserves a draft. At the mandatory intermission it opens pause, so the reward remains pending. From the Exchange it returns to the reward.

Committed actions use the existing deterministic atomic checkpoints. Backgrounding invalidates background solver work and suspends audio through the shared lifecycle. Ordinary backgrounding retains drafts in memory. If Android terminates the process, Continue Run restores the last committed checkpoint. System file pickers can temporarily rotate the display according to the file provider. Saves, settings and records stay in private app storage. Report and result-image exports ask for a destination through [Godot's native Android file dialog](https://docs.godotengine.org/en/4.7/classes/class_displayserver.html#class-displayserver-method-file-dialog-show). Cancelling or failing an export leaves the run unchanged.

## Alpha.10 handheld controls

| Action | Controller |
| --- | --- |
| Select or place | A. Menus, reward cards, and dialogs use standard A to activate and B to cancel. Button positions use Godot’s logical mapping across controller brands. |
| Cursor and rack | D-pad or left stick. Click left stick to switch between rack and board. In the rack, move left/right to focus a tile and use D-pad up/down to reorder it. |
| Direction | View/Select gives the HUD focus. Choose Direction, then press a D-pad direction. B returns to the selected cell. |
| Correct or confirm | X undoes. B deselects, removes the draft tile under the cursor, or clears a draft. Y adopts a visible Revelation preview, then a separate press confirms the draft. |
| Camera and slices | Bumpers step through slices. Right stick orbits. Click right stick to recenter or keep it pressed while moving the stick to pan. Triggers zoom. |
| Tools and menus | View/Select opens Board tools on a phone and focuses the HUD on all platforms. D-pad and A access the visible actions, including presets, finder, map and Powers. Menu/Start opens pause. |

On touch, hold the selected construction cell for approximately 400 ms to open the four signed directions. Movement cancels the hold, as do a second finger and a moving tile drag. Pick an arrow to keep constructing. The on-board arrow follows the chosen direction as the camera moves. The in-game Controller controls reference is in Settings.

## Alpha.11 controller follow-up

| Context | Left stick | D-pad | A / B |
| --- | --- | --- | --- |
| Title and dialogs | Move focus | Move focus | A activates. B closes or returns. B at the title highlights New Run. |
| Construction board | Move between cells | Set the signed writing direction relative to the screen | A on an empty cell opens its rack; B cancels the current selection or draft action. |
| Rack | Move left/right | Left/right focuses a tile. Up/down reorders it. | A places the tile at the armed cell and returns to the board. B returns to the board. |

The cursor advances to the next free cell after a tile is placed in the draft. Press A again to choose the next tile. Use Y to confirm the complete word or adopt a visible Revelation preview. L3 still switches rack and board manually, and LB/RB retain slice selection. The thumbstick deadzone filters drift. In Blessings, both movement controls reach enabled entries; in blank assignment, move down from the letter picker to OK and across to Cancel. B can also close the assignment.

Controller prompts appear on mapped controls while the controller is the active input method. Focused rack tiles use a high-contrast outline and grow slightly, with nearby tiles shifting to make room. Reduced Motion applies the same size change immediately.
