class Weapon_RSDarkStar_SecondaryFire extends BallisticInstantFire;

//=============================================================================
// FLAME CONTROL
//=============================================================================

var bool bIgnited;
var() Sound FireSoundLoop;
var Emitter DarkStarAdjustedFlashEmitter;
var bool bDarkStarFlashActive;


//=============================================================================
// FIRE CONTROL
//=============================================================================

function float MaxRange()
{
    return 1800;
}

function Weapon_RSDarkStar_FlameControl GetFireControl()
{
    return Weapon_RSDarkStar_Main(Weapon).GetFireControl();
}


//=============================================================================
// DARK STAR IMMOLATION
//=============================================================================

function ApplyDarkStarBurner(Actor Victim)
{
    local int i;
    local Weapon_RSDarkStar_Burner Burner;

    if (Weapon == None || Weapon.Role != ROLE_Authority || Pawn(Victim) == None)
        return;

    // Refresh an existing immolation effect.
    for (i = 0; i < Victim.Attached.Length; i++)
    {
        Burner = Weapon_RSDarkStar_Burner(Victim.Attached[i]);

        if (Burner != None)
        {
            Burner.Refresh();
            return;
        }
    }

    // Otherwise create a new immolation effect.
    Burner = Weapon.Spawn(Class'BW_WD002_KF.Weapon_RSDarkStar_Burner', Victim,, Victim.Location);

    if (Burner != None)
        Burner.Initialize(Victim);
}


//=============================================================================
// FIRE EFFECT
//=============================================================================

function DoFireEffect()
{
    local Vector Start, FireStart, End, HitLocation, HitNormal, Dir;
    local Actor Other;
    local float Dist;
    local int i;
    local array<int> HitPoints;
    local KFPawn HitPawn;
    local Weapon_RSDarkStar_FlameControl FireControl;
    local Weapon_RSDarkStar_Attachment DarkAttachment;
    local BallisticAttachment BA;

    if (Instigator == None || Weapon == None)
        return;

    Start = Instigator.Location + Instigator.EyePosition();
    FireStart = Start;

    Dir = Vector(Instigator.GetViewRotation());
    End = Start + Dir * MaxRange();

    Weapon.bTraceWater = true;

    for (i = 0; i < 20; i++)
    {
        Other = Instigator.HitPointTrace(HitLocation, HitNormal, End, HitPoints, Start,, 1);

        if (Other == None || (Other != Instigator && Other.Base != Instigator))
            break;

        Start = HitLocation + Dir * FMax(32, Other.CollisionRadius * 2 + 4);
    }

    Weapon.bTraceWater = false;

    if (Other == Instigator || (Other != None && Other.Base == Instigator))
        Other = None;

    if (Other != None && (FluidSurfaceInfo(Other) != None || WaterVolume(Other) != None))
        Other = None;

    BA = BallisticAttachment(Weapon.ThirdPersonActor);

    if (BA != None)
    {
        BA.BallisticHitEffectClass = None;
        BA.UpdateHit(Other, HitLocation, HitNormal);
    }

    Dist = VSize(HitLocation - FireStart);

    //=============================================================
	// INSTANT-HIT DAMAGE
	//=============================================================

	if (Other != None && !Other.bWorldGeometry)
	{
		// Register Dark Star attribution before damage is applied.
		if (Pawn(Other) != None)
		{
			FireControl = GetFireControl();

			if (FireControl != None)
				FireControl.MarkDarkStarVictim(Pawn(Other), Instigator);
		}

		HitPawn = KFPawn(Other);

		if (HitPawn != None)
		{
			if (!HitPawn.bDeleteMe)
				HitPawn.ProcessLocationalDamage(DamageMax, Instigator, HitLocation, Momentum * Dir, DamageType, HitPoints);
		}
		else if (!Other.IsA('HitScanBlockingVolume') && !Other.IsA('ExtendedZCollision'))
		{
			Other.TakeDamage(DamageMax, Instigator, HitLocation, Momentum * Dir, DamageType);
		}
	}

    //=============================================================
    // FLAME EFFECTS
    //=============================================================

    if (Other != None && (Other.bWorldGeometry || Mover(Other) != None))
    {
        if (KFPawn(Instigator) != None)
        {
            DarkAttachment = Weapon_RSDarkStar_Attachment(KFPawn(Instigator).WeaponAttachment);

            if (DarkAttachment != None)
                DarkAttachment.QueueFlameHit(HitLocation, HitNormal);
        }
    }

    FireControl = GetFireControl();

    if (FireControl != None)
    {
        if (Pawn(Other) != None)
        {
            ApplyDarkStarBurner(Other);

            FireControl.SpraySoak(Other, Instigator);
            FireControl.FireShot(FireStart, HitLocation, Dist, false, HitNormal, Instigator, Other);
        }
        else if (Other != None)
        {
            FireControl.FireShot(FireStart, HitLocation, Dist, true, HitNormal, Instigator, Other);
        }
        else
        {
            FireControl.FireShot(FireStart, End, MaxRange(), false, vect(0,0,0), Instigator, None);
        }
    }
}


//=============================================================================
// MUZZLE FLASH
//=============================================================================

simulated function InitEffects()
{
    Super.InitEffects();

    if (FlashEmitter != None && Weapon != None)
    {
        Weapon.AttachToBone(FlashEmitter, 'tip');

        class'BallisticEmitter'.static.StopParticles(FlashEmitter);
        bDarkStarFlashActive = false;

        // Adjust each newly created emitter only once.
        if (FlashEmitter != DarkStarAdjustedFlashEmitter)
        {
            FlashEmitter.SetRotation(FlashEmitter.Rotation + rot(0, 32768, 0));

            if (BallisticEmitter(FlashEmitter) != None)
                BallisticEmitter(FlashEmitter).ScaleEmitter(FlashEmitter, 0.3);

            DarkStarAdjustedFlashEmitter = FlashEmitter;
        }
    }
}

function FlashMuzzleFlash()
{
    if (FlashEmitter == None)
        return;

    FlashEmitter.SpawnParticle(1);
}


//=============================================================================
// FIRING ANIMATION AND SOUND
//=============================================================================

function PlayFiring()
{
    local name CurrentAnim;
    local float CurrentFrame, CurrentRate;

    Weapon.GetAnimParams(0, CurrentAnim, CurrentFrame, CurrentRate);

    if (CurrentAnim != FireLoopAnim)
        Weapon.LoopAnim(FireLoopAnim, FireAnimRate, 0.0);

    ClientPlayForceFeedback(FireForce);
    FireCount++;

    StartDarkStarFlash();

    if (FireSoundLoop != None)
        Weapon.AmbientSound = FireSoundLoop;

    if (!bIgnited)
    {
        if (FireSound != None)
            Weapon.PlayOwnedSound(FireSound, SLOT_Interact, TransientSoundVolume,, TransientSoundRadius);

        bIgnited = true;
    }
}


//=============================================================================
// FIRE PERMISSION
//=============================================================================

simulated function bool AllowFire()
{
    local KFWeapon KFW;

    if (Instigator == None || Weapon == None)
        return false;

    if (Instigator.HeadVolume != None && Instigator.HeadVolume.bWaterVolume)
    {
        if (bIgnited)
        {
            StopFiring();
            PlayFireEnd();
        }

        return false;
    }

    KFW = KFWeapon(Weapon);

    if (KFW == None || KFW.MagAmmoRemaining < 1)
    {
        if (bIgnited)
        {
            StopFiring();
            PlayFireEnd();
        }

        return false;
    }

    return Super.AllowFire();
}


//=============================================================================
// CONTINUOUS MUZZLE FLASH CONTROL
//=============================================================================

function StartDarkStarFlash()
{
    local int i;

    if (FlashEmitter == None || bDarkStarFlashActive)
        return;

    for (i = 0; i < FlashEmitter.Emitters.Length; i++)
    {
        FlashEmitter.Emitters[i].SpawnParticle(1);
    }

    bDarkStarFlashActive = true;
}

function StopDarkStarFlash()
{
    if (FlashEmitter == None || !bDarkStarFlashActive)
        return;

    class'BallisticEmitter'.static.StopParticles(FlashEmitter);

    bDarkStarFlashActive = false;
}


//=============================================================================
// STOP FIRING
//=============================================================================

simulated function StopFiring()
{
    Super.StopFiring();

    StopDarkStarFlash();

    bIgnited = false;

    if (Weapon != None)
        Weapon.AmbientSound = None;
}


//=============================================================================
// CLEANUP
//=============================================================================

simulated function DestroyEffects()
{
    Super.DestroyEffects();

    DarkStarAdjustedFlashEmitter = None;
    bDarkStarFlashActive = false;
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    bFiringDoesntAffectMovement=True

    FireLoopAnim="SecFireLoop"

    DamageMin=14.000000
    DamageMax=14.000000

    FlashEmitterClass=Class'BW_WD002_KF.Weapon_RSDarkStar_FlashEmitterFlame'
    bAltFire=False
	NoAmmoSound=None

    FireSoundLoop=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-AltFireLoop'
    TraceRange=(Min=1800.000000,Max=1800.000000)
    FireSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-AltFireStart'

    bPawnRapidFireAnim=True
    FireAnim="SecFireLoop"

    FireRate=0.090000

    AmmoClass=Class'BW_WD002_KF.Weapon_RSDarkStar_Ammo'
    AmmoPerFire=1

    ShakeRotMag=(X=64.000000,Y=64.000000,Z=64.000000)
    ShakeRotRate=(X=10000.000000,Y=10000.000000,Z=10000.000000)
    ShakeRotTime=2.000000

    ShakeOffsetMag=(X=-8.000000)
    ShakeOffsetRate=(X=-1000.000000)
    ShakeOffsetTime=1.500000

    bInstantHit=True
    bLeadTarget=False
    bTossed=False
    bSplashDamage=True
    bRecommendSplashDamage=False

    bWaitForRelease=False

    BotRefireRate=0.99
}