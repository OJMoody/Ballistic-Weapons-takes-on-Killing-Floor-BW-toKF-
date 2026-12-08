//=============================================================================
// BallisticShotgunFire
//=============================================================================
class BallisticShotgunFire extends KFShotgunFire;

var bool bDualFireLeft;
var bool bLastDualFireLeft;

var Emitter FlashEmitterLeft;

var bool bBerserk;

var bool bAltFire;
var bool bSkipFireAnimation;

var() name LastShotAnim;
var() float LastShotAnimRate;

var int ClientStartAmmo;

//=============================================================================
// BURST
//=============================================================================

var int BurstCount;
var int MaxBurst;
var bool bBurstMode;
var bool bBurstComplete;
var float BurstFireRateFactor;


//=============================================================================
// BALLISTIC ACCURACY
//=============================================================================

var float LastFireTime;
var int NumShotsInBurst;
var() float MaxSpread;
var() bool bAccuracyBonusForSemiAuto;

//=============================================================================
// BRASS EJECTION
//=============================================================================

var() class<Actor> BrassClass;
var() name BrassBone;
var() name BrassBoneLeft;
var() bool bBrassOnCock;
var() vector BrassOffset;


//=============================================================================
// BERSERK
//=============================================================================

function StartBerserk()
{
	bBerserk = true;
}

function StopBerserk()
{
	bBerserk = false;
}

function StartSuperBerserk()
{
}

function PostSpawnProjectile(Projectile P)
{
	Super.PostSpawnProjectile(P);

	if (bBerserk && P != None)
		P.Damage *= 1.33;
}


//=============================================================================
// BRASS EJECTION
//=============================================================================

function EjectBrass()
{
    local vector Start, X, Y, Z;
    local vector ViewOffset;
    local Coords C;
    local Actor BrassActor;
    local BallisticWeapon BW;
    local name EjectorBone;
    local int i;

    if (Level.NetMode == NM_DedicatedServer)
        return;

    BW = BallisticWeapon(Weapon);

    if (BW == None || Instigator == None || BrassClass == None)
        return;

    if (Level.DetailMode < DM_High)
        return;

    if (!Instigator.IsFirstPerson())
        return;

    if (PlayerController(Instigator.Controller) == None)
        return;

    if (PlayerController(Instigator.Controller).ViewTarget != Instigator)
        return;

    // Select the appropriate ejector bone.
    EjectorBone = BrassBone;

    if (BW.bDualWeapon && bLastDualFireLeft)
        EjectorBone = BrassBoneLeft;

    C = Weapon.GetBoneCoords(EjectorBone);

    ViewOffset = (0.9 / Weapon.DisplayFOV * 100
        * vect(1,0,0) * Instigator.ModifiedPlayerViewOffset(Weapon).X)
        >> Instigator.GetViewRotation();

    Weapon.GetViewAxes(X, Y, Z);

    Start = C.Origin
        + X * BrassOffset.X
        + Y * BrassOffset.Y
        + Z * BrassOffset.Z;

    BrassActor = Weapon.Spawn(BrassClass,,, Start, Rotator(C.XAxis));

    if (BrassActor == None)
        return;

    BrassActor.bHidden = true;

    i = BW.FPBrassList.Length;
    BW.FPBrassList.Length = i + 1;

    BW.FPBrassList[i].BrassActor = BrassActor;
    BW.FPBrassList[i].KillTime = Level.TimeSeconds + 0.35;
    BW.FPBrassList[i].WorldOffsetCorrection = ViewOffset;
}


//=============================================================================
// FIRE MODE
//=============================================================================

simulated function SwitchWeaponMode(byte NewMode)
{
	local BallisticWeapon BW;

	BurstCount = 0;
	bBurstComplete = false;

	BW = BallisticWeapon(Weapon);

	if (BW == None || NewMode >= BW.WeaponModes.Length)
		return;

	if (BW.WeaponModes[NewMode].ModeID ~= "WM_Burst" || BW.WeaponModes[NewMode].ModeID ~= "WM_BigBurst")
	{
		bBurstMode = true;
		MaxBurst = int(BW.WeaponModes[NewMode].Value);
		bWaitForRelease = false;
		bNowWaiting = false;
	}
	else if (BW.WeaponModes[NewMode].ModeID ~= "WM_FullAuto")
	{
		bBurstMode = false;
		MaxBurst = 0;
		bBurstComplete = false;
		bWaitForRelease = false;
		bNowWaiting = false;
	}
	else
	{
		bBurstMode = false;
		MaxBurst = 0;
		bBurstComplete = false;
		bWaitForRelease = true;
		bNowWaiting = false;
	}
}

simulated function ResetBurst()
{
	BurstCount = 0;
	bBurstComplete = false;
	bWaitForRelease = true;
	bNowWaiting = false;
}


//=============================================================================
// SPREAD
//=============================================================================

simulated function float GetSpread()
{
	local float NewSpread;
	local float AccuracyMod;

	AccuracyMod = 1.0;

	if (KFWeap == None)
		KFWeap = KFWeapon(Weapon);

	if (KFWeap != None && KFWeap.bAimingRifle)
		AccuracyMod *= 0.5;

	if (Instigator != None && Instigator.bIsCrouched)
		AccuracyMod *= 0.85;

	if (bAccuracyBonusForSemiAuto && bWaitForRelease)
		AccuracyMod *= 0.85;

	NumShotsInBurst += 1;

	if (Level.TimeSeconds - LastFireTime > 0.5)
	{
		NewSpread = Default.Spread;
		NumShotsInBurst = 0;
	}
	else
	{
		if (MaxSpread > 0)
			NewSpread = FMin(Default.Spread + (NumShotsInBurst * (MaxSpread / 6.0)), MaxSpread);
		else
			NewSpread = Default.Spread;
	}

	NewSpread *= AccuracyMod;

	return NewSpread;
}


//=============================================================================
// ALLOW FIRE
//=============================================================================

simulated function bool AllowFire()
{
    local BallisticWeapon BW;
    local int OldAmmoPerFire;
    local bool bCanFire;

    BW = BallisticWeapon(Weapon);

    if (BW != None && (BW.IsHoldingMelee() || BW.IsActionLocked()))
        return false;

    if (bBurstMode && bBurstComplete)
        return false;

    if (Weapon == None)
        return false;

    if (bAltFire)
    {
        OldAmmoPerFire = AmmoPerFire;
        AmmoPerFire = 0;
        bCanFire = Super(WeaponFire).AllowFire();
        AmmoPerFire = OldAmmoPerFire;
        return bCanFire;
    }

    if (BW != None && BW.MagAmmoRemaining < AmmoPerFire)
	{
		if (Weapon.Role < ROLE_Authority && bIsFiring && FireCount < ClientStartAmmo)
			return Super(WeaponFire).AllowFire();

		return false;
	}

	return Super(WeaponFire).AllowFire();
}

function PlayWeaponFireAnimation(name AnimName, float AnimRate, float TweenTime)
{
    local BallisticWeapon BW;

    BW = BallisticWeapon(Weapon);

    if (BW != None)
        BW.PlayFireAnimation(AnimName, AnimRate, TweenTime, 0);
    else
        Weapon.PlayAnim(AnimName, AnimRate, TweenTime);
}

function PlayFiring()
{
	local float RandPitch;
	local BallisticWeapon BW;
	local name DualFireAnim;

	BW = BallisticWeapon(Weapon);
	
	if (BW != None && BW.bDualWeapon && !bAltFire)
		bLastDualFireLeft = bDualFireLeft;

	if (BW != None && BW.bDualWeapon)
	{
		if (bAltFire)
			DualFireAnim = BW.GetDualAltFireAnim(bLastDualFireLeft);
		else
			DualFireAnim = BW.GetDualFireAnim(bLastDualFireLeft);
	}
	else
	{
		if (bAltFire)
			DualFireAnim = BW.AltFireAnimation;
		else
			DualFireAnim = FireAnim;
	}

	if (!bSkipFireAnimation && Weapon.Mesh != None && (BW == None || (!BW.bIsReloading && !BW.bBallisticReload)))
	{
		if (BW != None && !BW.bDualWeapon && BW.MagAmmoRemaining <= 0 && LastShotAnim != '' && Weapon.HasAnim(LastShotAnim))
		{
			PlayWeaponFireAnimation(LastShotAnim, LastShotAnimRate, TweenTime);
		}
		else if (FireCount > 0)
		{
			if (KFWeap.bAimingRifle)
			{
				if (BW != None && BW.bDualWeapon)
				{
					if (bAltFire)
						PlayWeaponFireAnimation(BW.GetDualAltSightFireAnim(bLastDualFireLeft), FireAnimRate, TweenTime);
					else
						PlayWeaponFireAnimation(BW.GetDualSightFireAnim(bLastDualFireLeft), FireAnimRate, TweenTime);
				}
				else if (Weapon.HasAnim(FireLoopAimedAnim))
				{
					PlayWeaponFireAnimation(FireLoopAimedAnim, FireLoopAnimRate, 0.0);
				}
				else if (Weapon.HasAnim(FireAimedAnim))
				{
					PlayWeaponFireAnimation(FireAimedAnim, FireAnimRate, TweenTime);
				}
				else
				{
					PlayWeaponFireAnimation(FireAnim, FireAnimRate, TweenTime);
				}
			}
			else
			{
				if (BW != None && BW.bDualWeapon)
					PlayWeaponFireAnimation(DualFireAnim, FireAnimRate, TweenTime);
				else if (bAltFire)
					PlayWeaponFireAnimation(DualFireAnim, FireAnimRate, TweenTime);
				else if (Weapon.HasAnim(FireLoopAnim))
					PlayWeaponFireAnimation(FireLoopAnim, FireLoopAnimRate, 0.0);
				else
					PlayWeaponFireAnimation(FireAnim, FireAnimRate, TweenTime);
			}
		}
		else
		{
			if (KFWeap.bAimingRifle)
			{
				if (BW != None && BW.bDualWeapon)
				{
					if (bAltFire)
						PlayWeaponFireAnimation(BW.GetDualAltSightFireAnim(bLastDualFireLeft), FireAnimRate, TweenTime);
					else
						PlayWeaponFireAnimation(BW.GetDualSightFireAnim(bLastDualFireLeft), FireAnimRate, TweenTime);
				}
				else if (Weapon.HasAnim(FireAimedAnim))
					PlayWeaponFireAnimation(FireAimedAnim, FireAnimRate, TweenTime);
				else
					PlayWeaponFireAnimation(FireAnim, FireAnimRate, TweenTime);
			}
			else
			{
				if (BW != None && BW.bDualWeapon)
					PlayWeaponFireAnimation(DualFireAnim, FireAnimRate, TweenTime);
				else
					PlayWeaponFireAnimation(FireAnim, FireAnimRate, TweenTime);
			}
		}
	}

	if (Weapon.Instigator != None && Weapon.Instigator.IsLocallyControlled() && Weapon.Instigator.IsFirstPerson() && StereoFireSound != None)
	{
		if (bRandomPitchFireSound)
		{
			RandPitch = FRand() * RandomPitchAdjustAmt;

			if (FRand() < 0.5)
				RandPitch *= -1.0;
		}

		Weapon.PlayOwnedSound(StereoFireSound, SLOT_Interact, TransientSoundVolume * 0.85,, TransientSoundRadius, (1.0 + RandPitch), false);
	}
	else
	{
		if (bRandomPitchFireSound)
		{
			RandPitch = FRand() * RandomPitchAdjustAmt;

			if (FRand() < 0.5)
				RandPitch *= -1.0;
		}

		Weapon.PlayOwnedSound(FireSound, SLOT_Interact, TransientSoundVolume,, TransientSoundRadius, (1.0 + RandPitch), false);
	}

	ClientPlayForceFeedback(FireForce);

	FireCount++;

	if (BW != None && BW.bDualWeapon && !bAltFire)
		bDualFireLeft = !bDualFireLeft;
}

simulated function DoAltFireEffect()
{
    local int OldAmmoPerFire;

    if (Weapon == None || Instigator == None)
        return;

    OldAmmoPerFire = AmmoPerFire;
    AmmoPerFire = 0;

    Super.ModeDoFire();

    AmmoPerFire = OldAmmoPerFire;

    BallisticWeapon(Weapon).ConsumeAltLoaded();
}

//=============================================================================
// FIRE
//=============================================================================

simulated event ModeDoFire()
{
    local float Rec;
    local float BurstRate;
    local BallisticWeapon BW;

    BW = BallisticWeapon(Weapon);

    if (bAltFire || (BW != None && BW.bAltLoaded && BW.bAltFirePlaying))
    {
        if (BW != None && BW.bAltLoaded)
            BW.DoAltFire();
        else
        {
            bAltFire = true;
            DoAltFireEffect();
            bAltFire = false;
        }

        return;
    }

    if (!AllowFire())
    {
        if (!(Weapon.Role < ROLE_Authority && bIsFiring && FireCount < ClientStartAmmo && BW.MagAmmoRemaining < AmmoPerFire))
			return;
    }

    if (bBurstMode && BurstCount == 0)
    {
        bWaitForRelease = false;
        bNowWaiting = false;
        bBurstComplete = false;
    }

    if (Instigator == None || Instigator.Controller == None)
        return;

    Spread = GetSpread();

    Rec = GetFireSpeed();

    FireRate = default.FireRate / Rec;
    FireAnimRate = default.FireAnimRate * Rec;

    LastFireTime = Level.TimeSeconds;

    Rec = 1;

    if (KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo) != None && KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo).ClientVeteranSkill != None)
    {
        Spread *= KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo).ClientVeteranSkill.Static.ModifyRecoilSpread(KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo), self, Rec);
    }

    if (Weapon.Owner != None && (AllowFire() || (Weapon.Role < ROLE_Authority && bIsFiring && FireCount < ClientStartAmmo && BW.MagAmmoRemaining < AmmoPerFire)) && !bFiringDoesntAffectMovement && Weapon.Owner.Physics != PHYS_Falling)
    {
        if (FireRate > 0.25)
        {
            Weapon.Owner.Velocity.X *= 0.1;
            Weapon.Owner.Velocity.Y *= 0.1;
        }
        else
        {
            Weapon.Owner.Velocity.X *= 0.5;
            Weapon.Owner.Velocity.Y *= 0.5;
        }
    }

    Super.ModeDoFire();

    if (Instigator.IsLocallyControlled())
        HandleRecoil(Rec);

    if (bBurstMode)
    {
        BurstCount++;

        if (BurstCount >= MaxBurst)
        {
            bBurstComplete = true;

            NextFireTime = Level.TimeSeconds + FireRate;

            bWaitForRelease = true;
            bNowWaiting = true;
        }
        else
        {
            BurstRate = FireRate * BurstFireRateFactor;
            NextFireTime = Level.TimeSeconds + BurstRate;
        }
    }

    Load = AmmoPerFire;
    HoldTime = 0;

    if (Instigator.PendingWeapon != Weapon && Instigator.PendingWeapon != None)
    {
        bIsFiring = false;
        Weapon.PutDown();
    }
}

// Handle setting new recoil
simulated function HandleRecoil(float Rec)
{
    local rotator NewRecoilRotation;
    local KFPlayerController KFPC;
    local KFPawn KFPwn;
    local vector AdjustedVelocity;
    local float AdjustedSpeed;

    if (Instigator != None)
    {
        KFPC = KFPlayerController(Instigator.Controller);
        KFPwn = KFPawn(Instigator);
    }

    if (KFPC == None || KFPwn == None)
        return;

    if (!KFPC.bFreeCamera)
    {
        if (Weapon != None &&
            ((Weapon.GetFireMode(0) != None && Weapon.GetFireMode(0).bIsFiring) ||
            (Weapon.GetFireMode(1) != None && Weapon.GetFireMode(1).bIsFiring)))
        {
            NewRecoilRotation.Pitch = RandRange(maxVerticalRecoilAngle * 0.5, maxVerticalRecoilAngle);
            NewRecoilRotation.Yaw = RandRange(maxHorizontalRecoilAngle * 0.5, maxHorizontalRecoilAngle);

            if (Rand(2) == 1)
                NewRecoilRotation.Yaw *= -1;

            if (Weapon.Owner != None && Weapon.Owner.Physics == PHYS_Falling &&
                Weapon.Owner.PhysicsVolume.Gravity.Z > class'PhysicsVolume'.default.Gravity.Z)
            {
                AdjustedVelocity = Weapon.Owner.Velocity;
                AdjustedVelocity.Z = 0;
                AdjustedSpeed = VSize(AdjustedVelocity);

                NewRecoilRotation.Pitch += (AdjustedSpeed * 3 * 0.5);
                NewRecoilRotation.Yaw += (AdjustedSpeed * 3 * 0.5);
            }
            else
            {
                NewRecoilRotation.Pitch += (VSize(Weapon.Owner.Velocity) * 3);
                NewRecoilRotation.Yaw += (VSize(Weapon.Owner.Velocity) * 3);
            }

            NewRecoilRotation.Pitch += (Instigator.HealthMax / Instigator.Health * 5);
            NewRecoilRotation.Yaw += (Instigator.HealthMax / Instigator.Health * 5);
            NewRecoilRotation *= Rec;

            KFPC.SetRecoil(NewRecoilRotation, RecoilRate * (default.FireRate / FireRate));
        }
    }
}

simulated function InitEffects()
{
	local BallisticWeapon BW;
	local name FlashBoneRight;
	local name FlashBoneLeft;

	Super.InitEffects();

	BW = BallisticWeapon(Weapon);

	if (BW == None)
		return;

	FlashBoneRight = BW.FlashBoneRight;
	FlashBoneLeft = BW.FlashBoneLeft;

	if (bAltFire)
	{
		FlashBoneRight = BW.AltFlashBoneRight;
		FlashBoneLeft = BW.AltFlashBoneLeft;
	}

	if (BW.bDualWeapon)
	{
		if (FlashEmitterLeft == None && FlashEmitterClass != None)
		{
			FlashEmitterLeft = Weapon.Spawn(FlashEmitterClass);
			Weapon.AttachToBone(FlashEmitterLeft, FlashBoneLeft);
		}

		if (FlashEmitter != None)
			Weapon.AttachToBone(FlashEmitter, FlashBoneRight);
	}
	else if (FlashEmitter != None)
	{
		Weapon.AttachToBone(FlashEmitter, FlashBoneRight);
	}
}

function FlashMuzzleFlash()
{
    local BallisticWeapon BW;

    BW = BallisticWeapon(Weapon);

    if (BW == None)
    {
        Super.FlashMuzzleFlash();

        if (!bBrassOnCock)
            EjectBrass();

        return;
    }

    if (!BW.bDualWeapon)
    {
        Super.FlashMuzzleFlash();

        if (!bBrassOnCock)
            EjectBrass();

        return;
    }

    if (bLastDualFireLeft)
    {
        if (FlashEmitterLeft != None)
            FlashEmitterLeft.Trigger(Weapon, Instigator);
    }
    else
    {
        if (FlashEmitter != None)
            FlashEmitter.Trigger(Weapon, Instigator);
    }

    if (!bBrassOnCock)
        EjectBrass();
}

simulated function DestroyEffects()
{
	Super.DestroyEffects();

	if (FlashEmitterLeft != None)
	{
		FlashEmitterLeft.Destroy();
		FlashEmitterLeft = None;
	}
}

simulated function ResetDualFire()
{
	bDualFireLeft = false;
	bLastDualFireLeft = false;
}

//=============================================================================
// STOP FIRING
//=============================================================================

simulated function StopFiring()
{
	Super.StopFiring();

	if (bAltFire)
		bAltFire = false;

	if (bBurstMode)
	{
		BurstCount = 0;
		bBurstComplete = false;
		bWaitForRelease = true;
		bNowWaiting = true;
		NextFireTime = Level.TimeSeconds + FireRate;
	}
	else
	{
		BurstCount = 0;
		bBurstComplete = false;
	}
}


//=============================================================================
// RESET ACCURACY
//=============================================================================

simulated function ResetAccuracy()
{
	NumShotsInBurst = 0;
	LastFireTime = 0;
}


//=============================================================================
// DEFAULTS
//=============================================================================

defaultproperties
{
	BurstFireRateFactor=0.75
	MaxSpread=0.12
	RecoilRate=0.1
    maxVerticalRecoilAngle=300
    maxHorizontalRecoilAngle=50
	
	BrassBone="ejector"
	BrassBoneLeft="ejector-2"
	bBrassOnCock=False
	BrassOffset=(X=0,Y=0,Z=0)
}