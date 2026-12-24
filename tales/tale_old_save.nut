// mode: campaign
// needs: worldgen
// stages: without -> with
// mods: mod_msu mod_hooks
//       with: blazing_deserts_plus@..

// Blazing Deserts+ added to a campaign begun without it

local function arenaTowns() {
    return ::World.EntityManager.getSettlements()
        .filter(@(_, s) s.isSouthern() && s.hasBuilding("building.arena"));
}

// The party that keeps the mod's sprites loaded
local function brushKeepers() {
    return ::World.getAllEntitiesAtPos(::World.getTileSquare(0, 0).Pos, 1.0)
        .filter(@(_, e) e.hasSprite("body") && e.getSprite("body").HasBrush
            && e.getSprite("body").getBrush().Name == "figure_blank_01").len();
}

stage("without", function () {
    test("a campaign, and one with an arena fight taken", function (t) {
        t.save("free");
        local c = ::new("scripts/contracts/contracts/arena_contract");
        c.setFaction(::World.FactionManager.getFactionOfType(::Const.Faction.Arena).getID());
        c.setHome(arenaTowns()[0]);
        c.setOrigin(arenaTowns()[0]);
        ::World.Contracts.addContract(c);
        c.start();
        c.setState("Running");
        t.save("taken");
    });
});

if (::Tales.Stage == "with") {
test("every arena offers fights, and keeps them in a save", function (t) {
    yield t.load("free");
    local offers = @() ::World.Arena.getArenas()
        .map(@(a) [a.getCityState().getID(), a.getCompositions().map(@(c) c.getDisplayName())]);
    local before = offers();
    t.eq(before.map(@(o) o[0]), arenaTowns().map(@(s) s.getID()));
    t.eq(before.filter(@(_, o) o[1].len() < 3), []);
    t.eq(brushKeepers(), 1);
    t.save("converted");
    yield t.load("converted");
    t.eq(offers(), before);
    t.eq(brushKeepers(), 1);
    yield t.days(2);
    t.eq(offers().len(), before.len());
});

test("a fight taken before is fought in the old arena, then the new one opens", function (t) {
    yield t.load("taken");
    local shown = [], arena = arenaTowns()[0].getBuilding("building.arena");
    local town = {
        getArenaDialogModule = @() {setArenaBuilding = @(_a) null},
        showArenaDialog = function () { shown.push("new"); }
    };
    // the old arena shows the contract itself
    local contracts = ::World.Contracts.get(), showContract = contracts.showContract;
    contracts.showContract <- function (_c) { shown.push(_c.getType()); };
    arena.onClicked(town);
    contracts.showContract <- showContract;
    ::World.Contracts.finishActiveContract(true);
    arena.onClicked(town);
    t.eq(shown, ["contract.arena", "new"]);
});
}
