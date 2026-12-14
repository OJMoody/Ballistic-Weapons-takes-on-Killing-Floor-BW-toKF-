class DarkStar_SoulGameRules extends GameRules;

//=============================================================================
// PENDING DARK STAR KILL
//=============================================================================

var Pawn PendingSoulVictim;
var Controller PendingSoulKiller;
var bool bPendingDarkStarSoul;
var Pawn PendingAuraVictim;
var bool bPendingDarkStarAuraKill;


//=============================================================================
// DAMAGE TYPE IDENTIFICATION
//=============================================================================

function bool IsDarkStarDamageType(class<DamageType> DT)
{
    if (class<Weapon_RSDarkStar_DTBurned>(DT) != None)
        return true;

    if (class<Weapon_RSDarkStar_DTImmolation>(DT) != None)
        return true;

    if (class<Weapon_RSDarkStar_DamageType>(DT) != None)
        return true;

    if (class<Weapon_RSDarkStar_RadiusDamageType>(DT) != None)
        return true;

    if (class<Weapon_RSDarkStar_DamageTypeFast>(DT) != None)
        return true;
		
	if (class<Weapon_RSDarkStar_MeleeDamageType>(DT) != None)
		return true;
	
    return false;
}


//=============================================================================
// DAMAGE ATTRIBUTION CLEANUP
//=============================================================================

function int NetDamage(
    int OriginalDamage,
    int Damage,
    Pawn Injured,
    Pawn InstigatedBy,
    Vector HitLocation,
    out Vector Momentum,
    class<DamageType> DamageType)
{
    return Super.NetDamage(
        OriginalDamage,
        Damage,
        Injured,
        InstigatedBy,
        HitLocation,
        Momentum,
        DamageType
    );
}


//=============================================================================
// DEATH DETECTION
//=============================================================================

function bool PreventDeath(
    Pawn Killed,
    Controller Killer,
    class<DamageType> DamageType,
    Vector HitLocation)
{
    local int i;
    local Weapon_RSDarkStar_SoulMarker Marker;
    local Controller SoulKiller;
    local bool bPrevented;

    // Clear any previous pending kill.
    bPendingDarkStarSoul = false;
    PendingSoulVictim = None;
    PendingSoulKiller = None;

    bPendingDarkStarAuraKill = false;
    PendingAuraVictim = None;

    if (KFMonster(Killed) != None)
    {
        // Identify Dark Star aura kills.
        if (IsDarkStarAuraDamageType(DamageType))
        {
            bPendingDarkStarAuraKill = true;
            PendingAuraVictim = Killed;
        }
        else
        {
            // First check direct Dark Star damage.
            if (Killer != None &&
                Killer.bIsPlayer &&
                IsDarkStarDamageType(DamageType))
            {
                bPendingDarkStarSoul = true;
                SoulKiller = Killer;
            }

            // Otherwise check the original Dark Star attribution marker.
            if (!bPendingDarkStarSoul)
            {
                for (i = 0; i < Killed.Attached.Length; i++)
                {
                    Marker = Weapon_RSDarkStar_SoulMarker(Killed.Attached[i]);

                    if (Marker == None ||
                        Marker.DarkStarInstigator == None ||
                        Marker.DarkStarController == None ||
                        !Marker.DarkStarController.bIsPlayer)
                        continue;

                    if (KFMonster(Killed).LastDamagedBy != Marker.DarkStarInstigator)
                        continue;

                    if (IsDarkStarDamageType(KFMonster(Killed).LastDamagedByType) ||
                        KFMonster(Killed).LastDamagedByType == class'DamTypeFlamethrower')
                    {
                        bPendingDarkStarSoul = true;
                        SoulKiller = Marker.DarkStarController;
                        break;
                    }
                }
            }

            if (bPendingDarkStarSoul)
            {
                PendingSoulVictim = Killed;
                PendingSoulKiller = SoulKiller;
            }
        }
    }

    bPrevented = Super.PreventDeath(
        Killed,
        Killer,
        DamageType,
        HitLocation
    );

    if (bPrevented)
    {
        bPendingDarkStarSoul = false;
        PendingSoulVictim = None;
        PendingSoulKiller = None;

        bPendingDarkStarAuraKill = false;
        PendingAuraVictim = None;
    }

    return bPrevented;
}

function bool IsDarkStarAuraDamageType(class<DamageType> DT)
{
    return class<Weapon_RSDarkStar_DTAura>(DT) != None;
}


//=============================================================================
// CONFIRMED KILL
//=============================================================================

function ScoreKill(Controller Killer, Controller Killed)
{
    local BW_KFPlayerController BWPC;
    local Controller SoulKiller;
    local KFMonster KilledMonster;
    local DarkStar_Soul NewSoul;
    local bool bAuraKill;

    if (Killed != None)
        KilledMonster = KFMonster(Killed.Pawn);

    // Identify whether this confirmed kill was caused by the aura.
    bAuraKill = (
        bPendingDarkStarAuraKill &&
        PendingAuraVictim != None &&
        Killed != None &&
        PendingAuraVictim == Killed.Pawn
    );

    // Preserve the existing kill-counter behaviour.
    if (!bAuraKill)
    {
        SoulKiller = Killer;

        if ((SoulKiller == None || !SoulKiller.bIsPlayer) &&
            KilledMonster != None &&
            KilledMonster.LastDamagedBy != None)
        {
            SoulKiller = KilledMonster.LastDamagedBy.Controller;
        }

        if (SoulKiller != None && SoulKiller.bIsPlayer &&
            KilledMonster != None)
        {
            BWPC = BW_KFPlayerController(SoulKiller);

            if (BWPC != None)
                BWPC.AddDarkStarSoul();
        }
    }

    // Spawn a physical soul only for a confirmed non-aura Dark Star kill.
    if (!bAuraKill &&
        bPendingDarkStarSoul &&
        PendingSoulVictim != None &&
        Killed != None &&
        PendingSoulVictim == Killed.Pawn &&
        PendingSoulKiller != None &&
        PendingSoulKiller.Pawn != None)
    {
        NewSoul = class'DarkStar_Soul'.static.SpawnSoul(
            PendingSoulVictim.Location,
            PendingSoulKiller.Pawn,
            PendingSoulVictim,
            Self
        );
    }

    // Clear pending kill information.
    bPendingDarkStarSoul = false;
    PendingSoulVictim = None;
    PendingSoulKiller = None;

    bPendingDarkStarAuraKill = false;
    PendingAuraVictim = None;

    // Preserve the original GameRules chain.
    Super.ScoreKill(Killer, Killed);
}


defaultproperties
{
}