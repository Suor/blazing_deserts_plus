// mode: campaign seed=bbtest-battle
// needs: ui
// mods: mod_msu mod_hooks blazing_deserts_plus@..

// The arena's choice of brothers

local ICONS = "$('.l-arena-selection-dialog-container .bro-entry').eq(%i).find('.status-container img')";
local MODULE = "Screens.WorldTownScreen.mArenaDialogModule";

local function hover(t, element) {
    t.js("(function () { " + element + ".trigger('mouseenter'); })()");
    yield t.untilJs("$('.tooltip-module').text().length > 0");
    t.state.shown <- t.js("$('.tooltip-module').text()");
    // Hidden, a tooltip keeps its text
    t.js("(function () { " + element + ".trigger('mouseleave');"
        + " $('.tooltip-module').empty(); })()");
}

test("injuries show over portraits, they and stats have tooltips", function (t) {
    local bros = t.roster();
    bros[0].getSkills().add(::new("scripts/skills/injury/broken_nose_injury"));
    bros[0].setHitpoints(10);
    bros[1].setHitpoints(10);
    bros[2].setHitpoints(bros[2].getHitpointsMax());

    local town = ::World.EntityManager.getSettlements()
        .filter(@(_, s) s.isSouthern() && s.hasBuilding("building.arena"))[0];
    ::World.State.enterLocation(town);
    yield t.until(@() ::World.State.getTownScreen().isVisible()
        && !::World.State.getTownScreen().isAnimating());
    town.getBuilding("building.arena").onClicked(::World.State.getTownScreen());
    yield t.untilJs("$('.l-arena-selection-dialog-container').is(':visible')");
    t.js(MODULE + ".showBroSelection()");
    yield t.frames(60);

    local wounded = "coui://gfx/ui/icons/days_wounded.png";
    local shown = [];
    foreach (i in [0, 1, 2])
        shown.push(t.js(::format(ICONS, i) + ".map(function () { return this.src; }).get()"));
    t.eq(shown, [["coui://gfx/ui/injury/injury_icon_22.png", wounded], [wounded], []]);

    foreach (title, element in {
        "Broken Nose": ::format(ICONS, 0) + ".eq(0)",
        "Light Wounds": ::format(ICONS, 0) + ".eq(1)",
        "Hitpoints": MODULE + ".mBroSelectionUIHelper.mLeftStatsRows.Hitpoints.Row",
        "Melee Skill": MODULE + ".mBroSelectionUIHelper.mRightStatsRows.MeleeSkill.Row"
    }) {
        foreach (_ in hover(t, element)) yield _;
        t.eq(t.state.shown.slice(0, title.len()), title);
    }
});
