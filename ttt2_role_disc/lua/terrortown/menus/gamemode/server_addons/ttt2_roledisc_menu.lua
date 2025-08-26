CLGAMEMODESUBMENU.base = "base_gamemodesubmenu"
CLGAMEMODESUBMENU.title = "ttt2_roledisc_title"

-- actual menu stuff
function CLGAMEMODESUBMENU:Populate(parent)
    local form = vgui.CreateTTT2Form(parent, "ttt2_roledisc_form1")
	form:MakeHelp({
        label = "ttt2_roledisc_help1",
    })
	form:MakeCheckBox({
        label = "ttt2_roledisc_label_enabled",
        serverConvar = "ttt2_roledisc_enabled",
    })
	form:MakeSlider({
        label = "ttt2_roledisc_label_max_discs",
        serverConvar = "ttt2_roledisc_max",
        min = 0,
        max = 10,
        decimal = 0,
    })
	form:MakeCheckBox({
        label = "ttt2_roledisc_label_alert_roundstart",
        serverConvar = "ttt2_roledisc_alert_on_round_start",
    })
	form:MakeCheckBox({
        label = "ttt2_roledisc_label_alert_use",
        serverConvar = "ttt2_roledisc_alert_on_use",
    })
end