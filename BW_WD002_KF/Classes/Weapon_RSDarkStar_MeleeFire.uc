class Weapon_RSDarkStar_MeleeFire extends BallisticMeleeFire;

//=============================================================================
// CHAINSAW VARIABLES
//=============================================================================

var bool bChainsawSelected;
var bool bChainsawRunning;
var bool bChainsawActive;
var bool bChainsawSoundActive;

var int ChainsawHitCount;

var float ChainsawTickTimer;
var float ChainsawDamageTimer;
var float ChainsawElapsedTime;

var() float ChainsawTickInterval;
var() float ChainsawDamage;

var() int ChainsawPitchStart;
var() int ChainsawPitchEnd;

var() name EmptyMeleePrepAnim;
var() name EmptyMeleeFireAnim;

var() name ChainsawPreLoopAnim;
var() name ChainsawLoopAnim;
var() name ChainsawEndAnim;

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

    if (KFWeapon(Weapon).MagAmmoRemaining < 1)
        return false;

    if (Weapon.AmmoAmount(0) < 1)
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
        FireAnim = ChainsawPreLoopAnim;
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
    local Weapon_RSDarkStar_Main BW;

    UpdateMeleeAnimation();

    bMeleeHolding = false;
    bMeleeStrikeAnimationPlayed = true;

    if (Weapon.Mesh != None && FireAnim != '' && Weapon.HasAnim(FireAnim))
        Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);

    if (bChainsawSelected)
    {
        bChainsawRunning = true;

        BW = Weapon_RSDarkStar_Main(Weapon);
        if (BW != None)
            BW.StartChainsawPan();

        bChainsawActive = false;

        ChainsawTickTimer = 0.0;
        ChainsawDamageTimer = 0.0;
        ChainsawElapsedTime = 0.0;
        ChainsawHitCount = 0;

        if (ChainsawFireSound != None)
            Weapon.PlaySound(ChainsawFireSound, SLOT_None, TransientSoundVolume);

        StartChainsawLoopSound();
    }
    else if (FireSound != None)
    {
        Weapon.PlaySound(FireSound, SLOT_None, TransientSoundVolume);
    }

    ClientPlayForceFeedback(FireForce);

    FireCount++;
}

//=============================================================================
// SERVER MELEE FIRING
//=============================================================================

function ServerPlayFiring()
{
    local Weapon_RSDarkStar_Main BW;

    UpdateMeleeAnimation();

    if (Weapon.Mesh != None && FireAnim != '' && Weapon.HasAnim(FireAnim))
        Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);

    if (bChainsawSelected)
    {
        bChainsawRunning = true;

        BW = Weapon_RSDarkStar_Main(Weapon);
        if (BW != None)
            BW.StartChainsawPan();

        bChainsawActive = false;

        ChainsawTickTimer = 0.0;
        ChainsawDamageTimer = 0.0;
        ChainsawElapsedTime = 0.0;
        ChainsawHitCount = 0;

        if (ChainsawFireSound != None)
            Weapon.PlaySound(ChainsawFireSound, SLOT_None, TransientSoundVolume);

        StartChainsawLoopSound();
    }
    else if (FireSound != None)
    {
        Weapon.PlaySound(FireSound, SLOT_None, TransientSoundVolume);
    }
}

//=============================================================================
// START CHAINSAW DAMAGE WINDOW
// Called from Notify_SwipePointStart.
//=============================================================================

simulated function StartChainsawAttack()
{
    if (!bChainsawRunning || bChainsawActive)
        return;

    if (Weapon == None || Instigator == None)
        return;

    bChainsawActive = true;
    ChainsawDamageTimer = 0.0;
    ChainsawHitCount = 0;
}

//=============================================================================
// END CHAINSAW DAMAGE WINDOW
// Called from Notify_SwipePointEnd.
//=============================================================================

simulated function EndChainsawAttack()
{
    bChainsawActive = false;
    ChainsawDamageTimer = 0.0;
}

//=============================================================================
// STOP CHAINSAW
//=============================================================================

simulated function StopChainsawAttack(bool bPlayStopSound)
{
    local bool bWasActive;
    local Weapon_RSDarkStar_Main BW;

    bWasActive = bChainsawRunning || bChainsawActive || bChainsawSoundActive;

    bChainsawRunning = false;
    bChainsawActive = false;
    bChainsawSoundActive = false;

    ChainsawHitCount = 0;
    ChainsawTickTimer = 0.0;
    ChainsawDamageTimer = 0.0;
    ChainsawElapsedTime = 0.0;

    if (Weapon != None)
    {
        BW = Weapon_RSDarkStar_Main(Weapon);
        if (BW != None)
            BW.SlowChainsawPan();

        if (Weapon.AmbientSound == ChainsawLoopSound)
            Weapon.AmbientSound = None;

        Weapon.SoundPitch = 64;

        if (bWasActive && bPlayStopSound && ChainsawStopSound != None)
            Weapon.PlaySound(ChainsawStopSound, SLOT_None, TransientSoundVolume);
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

    if (!bChainsawRunning)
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
        Weapon_RSDarkStar_Main(Weapon).BeginChainsawEnd();
        return;
    }

    // Update the chainsaw sound pitch.
    if (bChainsawSoundActive)
    {
        ChainsawElapsedTime += DT;

        PitchDuration = 1.0;

        PitchAlpha = FClamp(
            ChainsawElapsedTime / PitchDuration,
            0.0,
            1.0
        );

        Weapon.SoundPitch = int(
            float(ChainsawPitchStart)
            + float(ChainsawPitchEnd - ChainsawPitchStart) * PitchAlpha
        );
    }

    // Ammo consumption is server-authoritative.
    if (Weapon.Role == ROLE_Authority)
    {
        ChainsawTickTimer += DT;

        while (ChainsawTickTimer >= 0.2 && bChainsawRunning)
        {
            ChainsawTickTimer -= 0.2;

            if (!Weapon.ConsumeAmmo(0, 1.0)
                || KFWeapon(Weapon).MagAmmoRemaining <= 0)
            {
                Weapon_RSDarkStar_Main(Weapon).BeginChainsawEnd();
                return;
            }
        }
    }
    else if (KFWeapon(Weapon).MagAmmoRemaining <= 0)
    {
        Weapon_RSDarkStar_Main(Weapon).BeginChainsawEnd();
        return;
    }

    // Continuously process swipe damage while the damage window is open.
    if (!bChainsawActive || Weapon.Role != ROLE_Authority)
        return;

    ChainsawDamageTimer += DT;

    while (ChainsawDamageTimer >= ChainsawTickInterval && bChainsawActive)
    {
        ChainsawDamageTimer -= ChainsawTickInterval;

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

    OriginalHitEffectClass = MeleeHitEffectClass;

    if (bChainsawActive)
        MeleeHitEffectClass = class'Weapon_RSDarkStar_ChainsawHitEffects';

    MeleeDoTrace(
        StartTrace,
        PointAim,
        PointIndex == WallHitPoint,
        SwipePoints[PointIndex].Weight
    );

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

    if (bChainsawActive)
    {
        if (ChainsawImpactSound != None)
            Weapon.PlaySound(ChainsawImpactSound, SLOT_None, MeleeHitVolume,,,,false);
    }
    else
    {
        if (MeleeHitSounds.Length > 0)
            Weapon.PlaySound(MeleeHitSounds[0], SLOT_None, MeleeHitVolume,,,,false);
    }

    DamageFactor = GetDamageFactor(Victim, TraceStart, HitLocation);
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

    ChainsawTickInterval=0.083125
    ChainsawDamage=10.0

    ChainsawImpactSound=SoundGroup'BWKF_WD002_RSDS_SN.RSDS.Dark-Flesh'

    MeleeHitSounds(0)=Sound'KF_AxeSnd.Axe_HitFlesh'
    MeleeHitVolume=1.000000

    MeleeHitEffectClass=class'BW_Core_KF.BallisticMeleeWeaponHitEffectsSharp'
	DamageType=Class'BW_WD002_KF.Weapon_RSDarkStar_MeleeDamageType'

    ChainsawLoopSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Saw'
    ChainsawStopSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-SawClose'
    ChainsawFireSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-SawOpen'

    ChainsawPitchStart=64
    ChainsawPitchEnd=96

    ChainsawPreLoopAnim="MeleeFirePreLoop"
    ChainsawLoopAnim="MeleeLoop"
    ChainsawEndAnim="MeleeEnd"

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

    FireSound=SoundGroup'BWKF_WD002_RSDS_SN.RSDS.Dark-Melee'
    StereoFireSoundRef="BWKF_WD002_RSDS_SN.RSDS.Dark-Melee"

    bFireOnRelease=True
    bWaitForRelease=True
    bModeExclusive=True

    FireRate=0.450000
    AmmoPerFire=0

    FireAnimRate=1.000000
    TweenTime=0.100000
}