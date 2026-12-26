# Pictures for the FreeBiS gallery

These are not screenshots: `curseforge/render/render.py` loads the addon's own Lua files, gives them a small stand-in
for the game's interface and a made-up character (`render/wow_ui.lua`, `render/wow_data.lua`, `render/scenes.lua`), and
draws the frames the addon built. Icons are the game's own. Arial Narrow is replaced by Liberation Sans Narrow, tooltips
have a plain frame, and nothing of the 3D world is shown.

From the repo root, after a change to the addon:

```
pip install lupa pillow playwright
export WOW_TEXTURES=<clone of github.com/Gethe/wow-ui-textures, forever branch> FREECHAT=<folder of Free Chat>
python3 curseforge/render/render.py
python3 curseforge/build_gallery.py --published
```

The first command draws the pictures here (give it a scene name to draw only that one), the second builds `images/` and
`gallery.json` from `slides.json`. Look at every picture before publishing it.
