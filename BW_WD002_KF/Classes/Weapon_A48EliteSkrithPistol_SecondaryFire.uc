//=============================================================================
// A42SecondaryFire.
//
// Instant beam that varies in power depending on charge time and available ammo.
//=============================================================================
class Weapon_A48EliteSkrithPistol_SecondaryFire extends BallisticInstantFire;

var() float ChargeTime;
var() float FullChargeHoldTime;
var() Sound ChargeSound;

var bool bHasDischarged;
var int MaxChargeSteps;

var() float FullChargeStunDuration;
var bool bFullChargeShot;


//=============================================================================
// CHARGE ANIMATION
//=============================================================================

simulated function PlayPreFire()
{
    local Weapon_A48EliteSkrithPistol_Main A48;

    A48 = Weapon_A48EliteSkrithPistol_Main(Weapon);

    // A new charge can now discharge.
    bHasDischarged = false;

    // One step requires 6 rounds. Maximum is 5 steps.
    if (A48 != None)
        MaxChargeSteps = Min(5, A48.MagAmmoRemaining / 6);
    else
        MaxChargeSteps = 0;

    Weapon.AmbientSound = ChargeSound;
    Weapon.SoundPitch = 56;

    Weapon.LoopAnim('SecIdle', 1.0, TweenTime);
}


//=============================================================================
// CHARGE TIMING
//=============================================================================

simulated event ModeTick(float DT)
{
    local float RequiredChargeTime;

    Super.ModeTick(DT);

    if (!bIsFiring || bHasDischarged || MaxChargeSteps <= 0)
        return;

    // Charge time is reduced according to available ammunition.
    RequiredChargeTime = ChargeTime * float(MaxChargeSteps) / 5;

    // Automatically discharge after the one-second grace period.
    if (HoldTime >= RequiredChargeTime + FullChargeHoldTime)
        ModeDoFire();
}


//=============================================================================
// AMMO CHECK
//=============================================================================

simulated function bool AllowFire()
{
    local Weapon_A48EliteSkrithPistol_Main A48;

    A48 = Weapon_A48EliteSkrithPistol_Main(Weapon);

    // At least one 20% charge step must be available.
    if (A48 == None || A48.MagAmmoRemaining < 6)
        return false;

    return Super.AllowFire();
}


//=============================================================================
// TRACE
//=============================================================================

//=============================================================================
// TRACE
//=============================================================================

function DoTrace(Vector Start, Rotator Dir)
{
    local Vector X, End, HitLocation, HitNormal;
    local Actor Other;
    local BallisticAttachment WeapAttach;
    local array<int> HitPoints;
    local KFPawn HitPawn;
    local KFMonster HitMonster;
    local class<DamageType> A48DamageType;

    MaxRange();

    X = Vector(Dir);
    End = Start + TraceRange * X;

    Other = Instigator.HitPointTrace(
        HitLocation,
        HitNormal,
        End,
        HitPoints,
        Start,, 1
    );

    // Use the configured damage type, with the ZED Gun type as fallback.
    A48DamageType = DamageType;

    if (A48DamageType == None)
        A48DamageType = class'KFMod.DamTypeZEDGun';

    if (Other != None && Other != Instigator && Other.Base != Instigator)
    {
        WeapAttach = BallisticAttachment(Weapon.ThirdPersonActor);

        // Offset world impacts slightly away from the surface.
        if (Other.bWorldGeometry)
            HitLocation += 2.0 * HitNormal;

        // Notify the attachment of every valid hit.
        if (WeapAttach != None)
        {
            WeapAttach.BallisticHitEffectClass = HitEffectClass;
            WeapAttach.UpdateHit(Other, HitLocation, HitNormal);
        }

        if (!Other.bWorldGeometry)
        {
            // Apply damage to KFPawns.
            HitPawn = KFPawn(Other);

            if (HitPawn != None)
            {
                if (!HitPawn.bDeleteMe)
                {
                    HitPawn.ProcessLocationalDamage(
                        DamageMax,
                        Instigator,
                        HitLocation,
                        Momentum * X,
                        A48DamageType,
                        HitPoints
                    );
                }
            }
            else if (!Other.IsA('HitScanBlockingVolume')
                && !Other.IsA('ExtendedZCollision'))
            {
                Other.TakeDamage(
                    DamageMax,
                    Instigator,
                    HitLocation,
                    Momentum * X,
                    A48DamageType
                );
            }

            // Apply the stun to a directly hit living KFMonster.
            HitMonster = KFMonster(Other);

            if (bFullChargeShot
                && HitMonster != None
                && HitMonster.Health > 0)
            {
                HitMonster.SetZapped(
                    HitMonster.ZapThreshold,
                    Instigator
                );

                HitMonster.RemainingZap = FullChargeStunDuration;

                HitMonster.SetOverlayMaterial(
                    Material'KFZED_FX_T.Energy.ZED_overlay_Hit_Shdr',
                    FullChargeStunDuration,
                    true
                );
            }
        }
    }
    else
    {
        HitLocation = End;
        HitNormal = Normal(Start - End);
    }
}


//=============================================================================
// DISCHARGE
//=============================================================================

simulated event ModeDoFire()
{
    local Weapon_A48EliteSkrithPistol_Main A48;
    local int ChargeSteps;
    local int AmmoCost;
    local float ChargeScale;
    local float OldDamageMin;
    local float OldDamageMax;

    A48 = Weapon_A48EliteSkrithPistol_Main(Weapon);

    if (bHasDischarged || !AllowFire())
        return;

    // Determine the achieved charge in 20% increments.
    ChargeSteps = Min(MaxChargeSteps,
        int((HoldTime + 0.001) / (ChargeTime / 5)));

    // Recheck available ammo at discharge.
    ChargeSteps = Min(ChargeSteps, A48.MagAmmoRemaining / 6);

    // No shot below the minimum 20% charge.
    if (ChargeSteps < 1)
        return;

    bHasDischarged = true;

    ChargeScale = float(ChargeSteps) / 5;
    AmmoCost = ChargeSteps * 6;
	
	bFullChargeShot = (ChargeSteps >= 5);

    Weapon.AmbientSound = None;

    A48.NextAmmoTickTime = Level.TimeSeconds + 2;

    // Scale damage according to the achieved charge.
    OldDamageMin = DamageMin;
    OldDamageMax = DamageMax;

    DamageMin = default.DamageMin * ChargeScale;
    DamageMax = default.DamageMax * ChargeScale;

    // The fire mode's normal ammo consumption handles one round.
    // We manually deduct the remaining rounds below.
    AmmoPerFire = AmmoCost;
    Load = AmmoCost;

    Super.ModeDoFire();
	
	bFullChargeShot = false;

    if (Weapon.Role == ROLE_Authority)
        A48.MagAmmoRemaining -= AmmoCost - 1;

    // Restore the original values for the next shot.
    DamageMin = OldDamageMin;
    DamageMax = OldDamageMax;

    AmmoPerFire = default.AmmoPerFire;
}


//=============================================================================
// STOP CHARGING
//=============================================================================

simulated function StopFiring()
{
    Weapon.AmbientSound = None;

    Super.StopFiring();
}


//=============================================================================
// DEFAULTS
//=============================================================================

defaultproperties
{
    ChargeTime=3.000000
    FullChargeHoldTime=1.000000
	FullChargeStunDuration=2.500000

    ChargeSound=Sound'BWKF_WD002_A42_SN.A42.A42-Charge'
	FireSound=Sound'BWKF_WD002_A42_SN.A42.A42-SecFire'
	StereoFireSoundRef="BWKF_WD002_A42_SN.A42.A42-SecFire"
	
    AmmoClass=Class'BW_WD002_KF.Weapon_A48EliteSkrithPistol_Ammo'
    AmmoPerFire=30
	HitEffectClass=Class'BW_WD002_KF.Weapon_A48EliteSkrithPistol_ImpactEffects'
	DamageType=Class'KFMod.DamTypeZEDGun'

    DamageMin=60
    DamageMax=60

    MaxHoldTime=5.000000

    ShakeRotMag=(X=128.000000,Y=64.000000)
    ShakeRotRate=(X=10000.000000,Y=10000.000000,Z=10000.000000)
    ShakeRotTime=2.000000
    ShakeOffsetMag=(X=-8.000000)
    ShakeOffsetRate=(X=-160.000000)
    ShakeOffsetTime=2.000000

    bFireOnRelease=True

    // AI
    BotRefireRate=0.7
    bTossed=False
    bLeadTarget=False
    bInstantHit=True
    AimError=600
}