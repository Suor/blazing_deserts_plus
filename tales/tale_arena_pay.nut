// mode: campaign
// needs: worldgen
// mods: mod_msu mod_hooks blazing_deserts_plus@.. stdlib@dev

// What the arena pays, line by line, and how much money comes with it

local function win(_pay, _missing, _deaths) {
    local arena = ::World.Arena.getArenas()[0], flags = ::World.Statistics.getFlags();
    local comp = arena.getCompositions()[0];
    comp.setPay(_pay);
    ::World.Arena.setCurrentArena(arena);
    ::World.Arena.setCurrentComposition(comp.getID());
    flags.set(::BDP.Arena.Flags.EntrantsUnderMax, _missing);
    flags.set(::BDP.Arena.Flags.Deaths, _deaths);
    local event = ::new("scripts/events/events/special/arena_event"), list = [];
    event.onPrepare();
    local money = ::World.Assets.getMoney();
    event.giveRewards(list);
    return [::World.Assets.getMoney() - money, list
        .filter(@(_, l) l.icon == "ui/icons/asset_money.png")
        .map(@(l) ::std.Re.replace(l.text, @"\[/?color[^\]]*\]", ""))];
}

test("the pay and each bonus have a line, together they are what is paid", function (t) {
    local partial = " Crowns for fielding a partial force", fallen = " Crowns for your casualties";
    t.eq(win(420, 0, 0), [420, ["You gain 420 Crowns"]]);
    t.eq(win(575, 0, 0), [575, ["You gain 575 Crowns"]]);
    t.eq(win(420, 1, 0), [590, ["You gain 420 Crowns", "You gain 170" + partial]]);
    t.eq(win(420, 0, 1), [550, ["You gain 420 Crowns", "You gain 130" + fallen]]);
    t.eq(win(575, 2, 1), [1350, ["You gain 575 Crowns", "You gain 465" + partial,
                                 "You gain 310" + fallen]]);
});
