class Weapon_RSDarkStar_MeleeFire extends BallisticMeleeFire;

//=============================================================================
// CHAINSAW VARIABLES
//=============================================================================

var bool bChainsawSelected;
var bool bChainsawActive;
var bool bChainsawSoundActive;

var int ChainsawHitCount;

var float ChainsawTickTimer;
var float ChainsawElapsedTime;

var() int ChainsawAmmoCost;
var() int ChainsawMaxHits;

var() float ChainsawTickInterval;
var() float ChainsawDamage;

var() int ChainsawPitchStart;
var() int ChainsawPitchEnd;

var() name EmptyMeleePrepAnim;
var() name EmptyMeleeFireAnim;

var() Sound ChainsawLoopSound;
var() Sound ChainsawStopSound;
var() Sound ChainsawImpactSound;
var() Sound ChainsawFireSound;


//=============================================================================
// AMMO CHECK
//=============================================================================

simulated function bool HasChainsawAmmo()
{
    if (Weapon == None)
        return false;

    if (KFWeapon(Weapon).MagAmmoRemaining < ChainsawAmmoCost)
        return false;

    if (Weapon.AmmoAmount(0) < ChainsawAmmoCost)
        return false;

    return true;
}


//=============================================================================
// ANIMATION SELECTION
//=============================================================================

function UpdateMeleeAnimation()
{
    if (bChainsawSelected)
    {
        PreFireAnim = MeleePrepAnim;
        FireAnim = MeleeFireAnim;
    }
    else
    {
        PreFireAnim = EmptyMeleePrepAnim;
        FireAnim = EmptyMeleeFireAnim;
    }
}


//=============================================================================
// MELEE PREPARATION
//=============================================================================

simulated function PlayMeleeHold()
{
    if (Weapon == None)
        return;

    bChainsawSelected = HasChainsawAmmo();

    UpdateMeleeAnimation();

    bMeleeHolding = true;
    bMeleeStrikeAnimationPlayed = false;

    if (Weapon.Mesh != None
        && PreFireAnim != ''
        && Weapon.HasAnim(PreFireAnim))
    {
        Weapon.PlayAnim(PreFireAnim, 1.0, 0.0);
    }
}


//=============================================================================
// CHAINSAW SOUND
//=============================================================================

simulated function StartChainsawLoopSound()
{
    if (!bChainsawSelected || Weapon == None)
        return;

    if (bChainsawSoundActive)
        return;

    bChainsawSoundActive = true;

    ChainsawElapsedTime = 0.0;

    Weapon.SoundPitch = ChainsawPitchStart;
    Weapon.AmbientSound = ChainsawLoopSound;
}


//=============================================================================
// MELEE FIRING
//=============================================================================

function PlayFiring()
{
    UpdateMeleeAnimation();

    bMeleeHolding = false;
    bMeleeStrikeAnimationPlayed = true;

    if (Weapon.Mesh != None
        && FireAnim != ''
        && Weapon.HasAnim(FireAnim))
    {
        Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);
    }

    if (bChainsawSelected)
    {
        if (ChainsawFireSound != None)
            Weapon.PlaySound(ChainsawFireSound, SLOT_None, TransientSoundVolume);
    }
    else if (FireSound != None)
    {
        Weapon.PlaySound(FireSound, SLOT_None, TransientSoundVolume);
    }

    StartChainsawLoopSound();

    ClientPlayForceFeedback(FireForce);

    FireCount++;
}


//=============================================================================
// SERVER MELEE FIRING
//=============================================================================

function ServerPlayFiring()
{
    UpdateMeleeAnimation();

    if (Weapon.Mesh != None
        && FireAnim != ''
        && Weapon.HasAnim(FireAnim))
    {
        Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);
    }

    if (bChainsawSelected)
    {
        if (ChainsawFireSound != None)
            Weapon.PlaySound(ChainsawFireSound, SLOT_None, TransientSoundVolume);
    }
    else if (FireSound != None)
    {
        Weapon.PlaySound(FireSound, SLOT_None, TransientSoundVolume);
    }

    StartChainsawLoopSound();
}


//=============================================================================
// START CHAINSAW DAMAGE ATTACK
// Called from Notify_SwipePointStart in the weapon.
//=============================================================================

simulated function StartChainsawAttack()
{
    local int i;

    if (bChainsawActive || !bChainsawSelected)
        return;

    if (Weapon == None || Instigator == None)
        return;

    if (Weapon.Role == ROLE_Authority)
    {
        if (!HasChainsawAmmo())
            return;

        // Consume ten individual rounds.
        // KFWeapon decrements MagAmmoRemaining once per call.

        for (i = 0; i < ChainsawAmmoCost; i++)
        {
            if (!Weapon.ConsumeAmmo(0, 1.0))
                return;
        }
    }

    bChainsawActive = true;

    ChainsawHitCount = 0;
    ChainsawTickTimer = 0.0;
}


//=============================================================================
// END CHAINSAW ATTACK
// Called from Notify_SwipePointEnd in the weapon.
//=============================================================================

simulated function EndChainsawAttack()
{
    StopChainsawAttack(true);
}


//=============================================================================
// STOP CHAINSAW
//=============================================================================

simulated function StopChainsawAttack(bool bPlayStopSound)
{
    local bool bWasActive;

    bWasActive = bChainsawActive || bChainsawSoundActive;

    bChainsawActive = false;
    bChainsawSoundActive = false;

    ChainsawHitCount = 0;
    ChainsawTickTimer = 0.0;
    ChainsawElapsedTime = 0.0;

    if (Weapon != None)
    {
        if (Weapon.AmbientSound == ChainsawLoopSound)
            Weapon.AmbientSound = None;

        Weapon.SoundPitch = 64;

        if (bWasActive && bPlayStopSound && ChainsawStopSound != None)
        {
            Weapon.PlaySound(
                ChainsawStopSound,
                SLOT_None,
                TransientSoundVolume
            );
        }
    }
}


//=============================================================================
// RANDOM CHAINSAW SWIPE POINT
//=============================================================================

simulated function ProcessChainsawSwipePoint()
{
    local int PointIndex;

    if (!bChainsawActive)
        return;

    // Randomly select one of the four chainsaw trace positions.

    PointIndex = Rand(4) + 1;

    ProcessSwipePoint(PointIndex);
}


//=============================================================================
// CHAINSAW UPDATE
// Called by the main weapon's Tick.
//=============================================================================

simulated function UpdateChainsaw(float DT)
{
    local float PitchAlpha;
    local float PitchDuration;

    if (!bChainsawSoundActive && !bChainsawActive)
        return;

    if (Weapon == None || Instigator == None)
    {
        StopChainsawAttack(false);
        return;
    }

    if (Instigator.Health <= 0
        || Instigator.PendingWeapon != None
        || Instigator.Weapon != Weapon)
    {
        StopChainsawAttack(false);
        return;
    }

    // Update sound pitch from the beginning of MeleeFire.

    if (bChainsawSoundActive)
    {
        ChainsawElapsedTime += DT;

        PitchDuration = ChainsawTickInterval * ChainsawMaxHits;

        if (PitchDuration > 0.0)
        {
            PitchAlpha = FClamp(
                ChainsawElapsedTime / PitchDuration,
                0.0,
                1.0
            );

            Weapon.SoundPitch = int(
                float(ChainsawPitchStart)
                + float(ChainsawPitchEnd - ChainsawPitchStart)
                * PitchAlpha
            );
        }
    }

    // Damage attempts are only performed on the server.

    if (!bChainsawActive || Weapon.Role != ROLE_Authority)
        return;

    ChainsawTickTimer += DT;

    while (ChainsawTickTimer >= ChainsawTickInterval
        && ChainsawHitCount < ChainsawMaxHits)
    {
        ChainsawTickTimer -= ChainsawTickInterval;

        ProcessChainsawSwipePoint();

        ChainsawHitCount++;
    }
}


//=============================================================================
// DAMAGE FACTOR
//=============================================================================

function float GetDamageFactor(
    Actor Victim,
    Vector StartTrace,
    Vector HitLocation
)
{
    if (bChainsawActive)
        return ChainsawDamage / MeleeDamageMax;

    return Super.GetDamageFactor(Victim, StartTrace, HitLocation);
}


//=============================================================================
// SWIPE POINT PROCESSING
//=============================================================================

function ProcessSwipePoint(int PointIndex)
{
    local Vector StartTrace;
    local Rotator Aim;
    local Rotator PointAim;
    local class<KFMeleeHitEffect> OriginalHitEffectClass;

    if (Instigator == None)
        return;

    if (PointIndex < 0 || PointIndex >= NumSwipePoints)
        return;

    StartTrace = Instigator.Location + Instigator.EyePosition();
    Aim = AdjustAim(StartTrace, AimError);

    if (SwipePoints[PointIndex].Weight < 0)
        return;

    PointAim = Rotator(Vector(SwipePoints[PointIndex].Offset) >> Aim);

    // Temporarily select the appropriate surface hit effect.

    OriginalHitEffectClass = MeleeHitEffectClass;

    if (bChainsawActive)
        MeleeHitEffectClass = class'Weapon_RSDarkStar_ChainsawHitEffects';

    MeleeDoTrace(
        StartTrace,
        PointAim,
        PointIndex == WallHitPoint,
        SwipePoints[PointIndex].Weight
    );

    // Restore the original hit effect class.

    MeleeHitEffectClass = OriginalHitEffectClass;

    while (SwipeHits.Length > 0)
    {
        ApplyMeleeDamage(
            SwipeHits[0].Victim,
            SwipeHits[0].HitLoc,
            StartTrace,
            SwipeHits[0].HitDir
        );

        SwipeHits.Remove(0, 1);
    }
}


//=============================================================================
// DAMAGE APPLICATION
// Selects the correct impact sound for each melee type.
//=============================================================================

function ApplyMeleeDamage(
    Actor Victim,
    Vector HitLocation,
    Vector TraceStart,
    Vector HitDir
)
{
    local KFPawn HitPawn;
    local KFWeaponAttachment WeapAttach;
    local float Damage;
    local float DamageFactor;
    local array<int> HitPoints;

    if (Victim == None || Victim == Instigator)
        return;

    //-------------------------------------------------------------------------
    // IMPACT SOUND
    //-------------------------------------------------------------------------

    if (bChainsawActive)
    {
        // Powered chainsaw impact sound.

        if (ChainsawImpactSound != None)
        {
            Weapon.PlaySound(
                ChainsawImpactSound,
                SLOT_None,
                MeleeHitVolume,,,,false
            );
        }
    }
    else
    {
        // Empty melee uses the standard KF axe flesh impact sound.

        if (MeleeHitSounds.Length > 0)
        {
            Weapon.PlaySound(
                MeleeHitSounds[0],
                SLOT_None,
                MeleeHitVolume,,,,false
            );
        }
    }

    //-------------------------------------------------------------------------
    // DAMAGE
    //-------------------------------------------------------------------------

    DamageFactor = GetDamageFactor(
        Victim,
        TraceStart,
        HitLocation
    );

    Damage = MeleeDamageMax * DamageFactor;

    HitPawn = KFPawn(Victim);

    if (HitPawn != None)
    {
        if (HitPawn.bDeleteMe)
            return;

        HitPawn.ProcessLocationalDamage(
            Damage,
            Instigator,
            HitLocation,
            Momentum * HitDir,
            DamageType,
            HitPoints
        );
    }
    else
    {
        Victim.TakeDamage(
            Damage,
            Instigator,
            HitLocation,
            Momentum * HitDir,
            DamageType
        );
    }

    //-------------------------------------------------------------------------
    // THIRD-PERSON HIT EFFECT
    //-------------------------------------------------------------------------

    WeapAttach = KFWeaponAttachment(Weapon.ThirdPersonActor);

    if (WeapAttach != None)
    {
        WeapAttach.UpdateHit(
            Victim,
            HitLocation,
            Normal(HitLocation - TraceStart)
        );
    }
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    SwipePoints(0)=(Weight=3,Offset=(Pitch=2048,Yaw=2048))
    SwipePoints(1)=(Weight=1,Offset=(Pitch=500,Yaw=500))
    SwipePoints(2)=(Weight=1,Offset=(Pitch=-500,Yaw=500))
    SwipePoints(3)=(Weight=1,Offset=(Pitch=-500,Yaw=-500))
    SwipePoints(4)=(Weight=1,Offset=(Pitch=500,Yaw=-500))

    ChainsawAmmoCost=10
    ChainsawMaxHits=20
    ChainsawTickInterval=0.083125
    ChainsawDamage=10.0

    ChainsawImpactSound=SoundGroup'BWKF_RSDS_SN.RSDS.Dark-Flesh'

    MeleeHitSounds(0)=Sound'KF_AxeSnd.Axe_HitFlesh'
    MeleeHitVolume=1.000000

    MeleeHitEffectClass=class'BW_Core_KF.BallisticMeleeWeaponHitEffectsSharp'

    ChainsawLoopSound=Sound'BWKF_RSDS_SN.RSDS.Dark-Saw'
    ChainsawStopSound=Sound'BWKF_RSDS_SN.RSDS.Dark-SawClose'
	ChainsawFireSound=Sound'BWKF_RSDS_SN.RSDS.Dark-SawOpen'

    ChainsawPitchStart=64
    ChainsawPitchEnd=96

    MeleePrepAnim="MeleePrep"
    MeleeFireAnim="MeleeFire"

    EmptyMeleePrepAnim="MeleePrepEmpty"
    EmptyMeleeFireAnim="MeleeFireEmpty"

    WallHitPoint=2
    NumSwipePoints=5

    TraceExtent=(X=0.000000,Y=15.000000,Z=15.000000)
    TraceRange=140.000000

    MeleeDamageMin=60.000000
    MeleeDamageMax=60.000000

    Momentum=100.000000

    MaxBonusHoldTime=1.500000
    ChargeDamageBonusFactor=1.000000

    bCanBackstab=True
    FlankDamageMult=1.150000
    BackDamageMult=1.300000

    FireSound=SoundGroup'BWKF_RSDS_SN.RSDS.Dark-Melee'
    StereoFireSoundRef="BWKF_RSDS_SN.RSDS.Dark-Melee"

    bFireOnRelease=True
    bWaitForRelease=True
    bModeExclusive=True

    FireRate=0.450000
    AmmoPerFire=0

    FireAnimRate=1.000000
    TweenTime=0.100000
}