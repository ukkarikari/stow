module Keybinds where

-- local
import Appearance (myXPConfig, gsXPConfig)
import Layouts
import Utilities
--

import XMonad.Actions.DynamicWorkspaces qualified as DW
import XMonad.Actions.GridSelect (bringSelected)
import XMonad.Actions.PerLayoutKeys (bindByLayout)
import XMonad.Actions.PerWorkspaceKeys (bindOn)
import XMonad.Actions.WindowMenu (windowMenu)
import XMonad.Actions.WithAll (killAll)
import XMonad.Core (X, spawn)
import XMonad.Layout.BoringWindows qualified as BW
import XMonad.Layout.Magnifier
import XMonad.Layout.MultiToggle qualified as MT
import XMonad.Layout.MultiToggle.Instances (StdTransformers (MIRROR))
import XMonad.Layout.ResizableTile
import XMonad.Layout.ToggleLayouts qualified as TL
import XMonad.Layout.WindowArranger
import XMonad.Operations (sendMessage, windows)
import XMonad.Prompt.Pass (passPrompt)
import XMonad.Prompt.Shell (shellPrompt)
import XMonad.Prompt.Workspace (workspacePrompt)
import XMonad.StackSet qualified as W
import XMonad.Hooks.RefocusLast (toggleFocus)


myKeybs =
  windowKeybinds
    ++ utilityKeybinds
    ++ tempKeybinds

-- Keybinds :: [(String, X ())]
windowKeybinds =
  [ 

    -- focus (TODO: FIX TOGGLE FOCUS) 
    ("M-i", toggleFocus),
    ("M-k", BW.focusUp),
    ("M-j", BW.focusDown),
    ("M-m", BW.focusMaster),


    -- window (w)
    ("M-w b", BW.markBoring),
    ("M-w B", BW.clearBoring),
    ("M-w r", renameFocusedPrompt myXPConfig),


    -- workspaces (s)
    ("M-<Tab>", myWorkspaceSelector myWorkspaceGSConfig),
    ("M-S-<Tab>", bringSelected myWindowGSConfig),

    ("M-s n", workspacePrompt gsXPConfig gotoWorkspace),
    ( "M-s <Backspace>",
      do
        killAll
        DW.removeWorkspace
    ),

    -- increase/decrease slave size
    ("M-z", sendMessage MirrorShrink),
    ("M-a", sendMessage MirrorExpand),
    
    -- magnifier keys
    ("M-=", sendMessage Toggle),
    ("M-S-=", sendMessage MagnifyMore),
    ("M--", sendMessage MagnifyLess),

    --		-- layout modifiers --
   -- mirror
    ("M-S-m", sendMessage $ MT.Toggle MIRROR),
    ("M-S-o", sendMessage $ MT.Toggle LAYOVERWRITE),

    --		--  floating window layout  --
    -- movmt
    ("M-S-h", sendMessage (MoveLeft 45)),
    ("M-S-l", sendMessage (MoveRight 45)),
    ( "M-S-k",
      bindByLayout
        [ (myFloatString, sendMessage (MoveUp 45)),
          ("", windows W.swapUp)
        ]
    ),
    ( "M-S-j",
      bindByLayout
        [ (myFloatString, sendMessage (MoveDown 45)),
          ("", windows W.swapDown)
        ]
    ),
    -- resize
    ("M-C-h", sendMessage (DecreaseLeft 35)),
    ("M-C-l", sendMessage (IncreaseRight 35)),
    ("M-C-k", sendMessage (DecreaseUp 35)),
    ("M-C-j", sendMessage (IncreaseDown 35)),
    -- , ("M-S-g", sendMessage $ SetGeometry (Rectangle 200 100 500 300))
    ("M-S-g", cycleGeometry)
  ]

utilityKeybinds =
  [ 
    -- shell prompts
    ("M-S-p", passPrompt myXPConfig),
    ("M-p", shellPrompt myXPConfig),
    -- toggle layouts
    ("M-S-f", sendMessage TL.ToggleLayout),
    -- screenshot
    ("<Print>", spawn printScreen),
    ("S-<Print>", spawn xclipPrint),
    ("C-S-<Print>", spawn stickyPrint),

    -- screen lock
    ("<XF86ScreenSaver>", spawn lockCmd),
    ("M-S-C-s", spawn lockCmd),

    -- audio
    ("<XF86AudioLowerVolume>", spawn "wpctl set-volume @DEFAULT_AUDIO_SINK@ 20%-"),
    ("<XF86AudioRaiseVolume>", spawn "wpctl set-volume @DEFAULT_AUDIO_SINK@ 20%+"),
    ("<XF86AudioMute>", spawn "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
  ]
  where
    format = "%F-%H%M%S.png"
	mkPrint action = "scrot -s -f -e '" ++ action ++ "' /var/tmp/" ++ format
	clipboardAction = "xclip -selection clipboard -t image/png -i \"$f\""

	xclipPrint = mkPrint clipboardAction
	stickyPrint = mkPrint $ clipboardAction ++ " && vimiv \"$f\""
    printScreen = "scrot -f ~/Documents/Pictures/Screenshots/" ++ format

    lockCmd =
        "i3lock -c 00000022"
		++ " --verif-font=Unifont --wrong-font=Unifont"
		++ " --ring-color ffffff20 --inside-color 00000000"
		++ " --line-color 00000000 --keyhl-color ffffffaa"


tempKeybinds =
  [
    ("M-C-m", spawn bin ++ "micloopback"),  -- toggle mic feedback
    ("M-C-d", spawn bin ++ "status-window") -- debug window test
  ]
  where
	bin = "$HOME/.config/xmonad/"

myRemovedKeys =
  [ 
    "M-S-q" -- disable default exit
  , "M-p"   -- disable default dmenu
  ]
  ++ map ("M-" ++) ["1" .. "9"]
  ++ map ("M-S-" ++) ["4", "5", "6", "9"]
