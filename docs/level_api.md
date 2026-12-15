# Level API

Another app can run one Matfab level and get back whether the player finished it. The app embeds the Godot engine as a library, loads Matfab's exported project, and names the level on Godot's command line. Matfab plays that level only, without its menus, and reports to the app through a Godot plugin the app registers. The app keeps no copy of Matfab's code or data: it builds from Matfab's export.

Učko (the quiz app) uses this for the Bitna matematika minigame, which runs the `bit_01` level.

## Starting a level

Pass the level id as a user argument, after `--`:

```shell
godot --path mat-fab -- --matfab-level=bit_01
```

A level id is the file name of the level in `data/levels/` without `.tres`: `r0_01`, `r6_03`, `bit_01`. Renaming a level file changes its id and breaks every app that asks for it.

With `--matfab-level`, Matfab:

- opens the level directly, without the main menu
- starts it from its layout every time, ignoring a saved world, so a level the app already saw completed can be played again
- shows the level's tutorial and the complete screen as usual
- quits instead of opening the main menu or level select: the pause menu's main menu button, the complete screen's button and Android back from the complete screen all end the run

Without the argument Matfab runs as the normal game and the API does nothing.

## Getting the outcome

Matfab calls methods on the engine singleton `MatfabHost`. On Android that is a `GodotPlugin` the host app returns from `GodotHost.getHostPlugins()`, with `getPluginName()` = `"MatfabHost"` and the methods below marked `@UsedByGodot`. When no `MatfabHost` singleton exists (a desktop run, the tests), Matfab prints each call to stdout instead, for example `MatfabHost.onLevelStarted["bit_01"]`.

| Method | When |
|---|---|
| `onLevelStarted(levelId: String)` | the level is open and playing |
| `onLevelCompleted(levelId: String, seconds: Int)` | the mothership has every goal number; `seconds` counts from the start of the run |
| `onLevelClosed(levelId: String, completed: Boolean)` | the player left the level; Matfab quits right after this call |
| `onLevelNotFound(levelId: String)` | no level has that id; Matfab quits right after this call |

`onLevelCompleted` comes before `onLevelClosed`, while the complete screen is up. A run that ends any other way (the process is killed, the app is swiped away) sends neither, so the host treats a missing outcome as not completed.

Godot calls these on its render thread.

## Android host

The host needs three things:

1. **The Godot library**, the same version Matfab is made with: `org.godotengine:godot:4.7.2.stable` from Maven Central.
2. **Matfab's exported project in the APK assets.** Export a pack with the `Android` preset and unzip it into the app's assets:

   ```shell
   godot --headless --path mat-fab --export-pack Android matfab.zip
   ```

   Godot reads `project.binary` and the rest of the project from the root of the assets folder. Do this as a build step from the Matfab repository so the host never holds a copy that goes stale.

   The imported resources and the class cache are in `.godot/`, and Android's default asset filter drops every name that starts with a dot. Without them every script fails to parse and the level never loads. Use the same filter as Godot's own Android template:

   ```kotlin
   android {
       androidResources {
           ignoreAssetsPattern = "!.svn:!.git:!.gitignore:!.ds_store:!*.scc:<dir>_*:!CVS:!thumbs.db:!picasa.ini:!*~"
       }
   }
   ```
3. **An activity that hosts Godot**, subclassing `org.godotengine.godot.GodotActivity`:

   ```kotlin
   class MatfabActivity : GodotActivity(), MatfabHostPlugin.Listener {
       override fun getCommandLine(): List<String> =
           super.getCommandLine() + listOf("--", "--matfab-level=$levelId")

       override fun getHostPlugins(engine: Godot): Set<GodotPlugin> =
           setOf(MatfabHostPlugin(engine, this))

       // Finish only this activity; GodotActivity's own quit also removes the task.
       override fun onGodotForceQuit(instance: Godot) {
           runOnUiThread { finish() }
       }
   }
   ```

   Declare it in its own process, for example `android:process=":matfab"`. Godot starts once per process and cannot start again after it quits, and GodotActivity's default quit kills the process and calls `finishAndRemoveTask()`, which would close the host app too. With a separate process the host can end that process when the activity finishes and start a fresh one for the next level.

Return the outcome with `setResult` from the plugin callbacks (it is safe to call from the render thread) and read it with an `ActivityResultContract`. Učko's `app/src/main/java/si/uckoquiz/app/games/matfab/` is a complete example.

## Adding a level for an app

1. Make the level as usual: a `LevelDef` resource in `data/levels/`. Its file name is the id apps use.
2. Give it a tutorial if it introduces blocks the player has not seen; the run shows it.
3. Tell the app the id. Učko takes it from the lesson JSON: a task with `"game": "matfab"` and `"config": { "level": "<id>" }`.

## Bits level

`bit_01` (Biti in logična vrata, group Bitna matematika) is the level made for this. Its ore holds only ones; the mothership asks for three zeros and then three ones. The blocks are:

| Block | Id | Inputs | Output |
|---|---|---|---|
| Vrata NE | `bit_not` | one bit | `1 - a` |
| Vrata IN | `bit_and` | two bits | `a & b` |
| Vrata ALI | `bit_or` | two bits | `a \| b` |

A gate drops any number that is not 0 or 1, the same way the divider drops a division that does not come out whole.
