class Weapon_GRS9DualPistol_Main extends BallisticWeapon;

//=============================================================================
// GRS9 AMBIENT FX
//=============================================================================

var Weapon_GRS9DualPistol_AmbientFX AmbientFX;
var Weapon_GRS9DualPistol_LaserGlowFX LaserGlowFX;


//=============================================================================
// CONVERT TO SINGLE
//=============================================================================

function Weapon_GRS9Pistol_Main ConvertToSingle()
{
	local Weapon_GRS9Pistol_Main SingleWeapon;
	local Weapon_GRS9DualPistol_SecondaryFire GRS9Fire;
	local Weapon_GRS9Pistol_SecondaryFire SingleFire;

	if (Instigator == None)
		return None;

	SingleWeapon = Spawn(Class'Weapon_GRS9Pistol_Main');

	if (SingleWeapon == None)
		return None;

	SingleWeapon.GiveTo(Instigator);

	SingleWeapon.Ammo[0].AmmoAmount = AmmoAmount(0) / 2;
	SingleWeapon.MagAmmoRemaining = MagAmmoRemaining / 2;

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None)
	{
		SingleFire = Weapon_GRS9Pistol_SecondaryFire(SingleWeapon.FireMode[1]);

		if (SingleFire != None)
			SingleFire.GRS9Battery = GRS9Fire.GRS9Battery;
	}

	return SingleWeapon;
}


//=============================================================================
// DROP DUAL WEAPON
//=============================================================================

function DropFrom(vector StartLocation)
{
	local int m;
	local Pickup Pickup;
	local Inventory I;
	local int AmmoThrown, OtherAmmo;
	local Weapon_GRS9DualPistol_SecondaryFire GRS9Fire;
	local Weapon_GRS9Pistol_SecondaryFire SingleFire;
	local float BatteryToTransfer;

	if (!bCanThrow)
		return;

	AmmoThrown = AmmoAmount(0);

	ClientWeaponThrown();

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None)
	{
		BatteryToTransfer = GRS9Fire.GRS9Battery;
		GRS9Fire.ResetGRS9Laser();
	}

	for (m = 0; m < NUM_FIRE_MODES; m++)
	{
		if (FireMode[m] != None && FireMode[m].bIsFiring)
			StopFire(m);
	}

	if (Instigator != None)
		DetachFromPawn(Instigator);

	if (Instigator != None && Instigator.Health > 0)
	{
		OtherAmmo = AmmoThrown / 2;
		AmmoThrown -= OtherAmmo;

		I = Spawn(Class'Weapon_GRS9Pistol_Main');

		if (I != None)
		{
			I.GiveTo(Instigator);

			Weapon(I).Ammo[0].AmmoAmount = OtherAmmo;
			Weapon_GRS9Pistol_Main(I).MagAmmoRemaining = MagAmmoRemaining / 2;

			SingleFire = Weapon_GRS9Pistol_SecondaryFire(Weapon(I).FireMode[1]);

			if (SingleFire != None)
				SingleFire.GRS9Battery = BatteryToTransfer;

			MagAmmoRemaining = Max(MagAmmoRemaining - Weapon_GRS9Pistol_Main(I).MagAmmoRemaining, 0);
		}
	}

	Pickup = Spawn(PickupClass,,, StartLocation);

	if (Pickup != None)
	{
		Pickup.InitDroppedPickupFor(self);
		Pickup.Velocity = Velocity;

		WeaponPickup(Pickup).AmmoAmount[0] = AmmoThrown;

		if (KFWeaponPickup(Pickup) != None)
			KFWeaponPickup(Pickup).MagAmmoRemaining = MagAmmoRemaining;

		if (Instigator != None && Instigator.Health > 0)
			WeaponPickup(Pickup).bThrown = true;
	}

	Destroyed();
	Destroy();
}


//=============================================================================
// GIVE TO
//=============================================================================

function GiveTo(Pawn Other, optional Pickup Pickup)
{
	local Inventory I;
	local int OldAmmo;
	local bool bNoPickup;
	local Weapon_GRS9Pistol_SecondaryFire SingleFire;
	local Weapon_GRS9DualPistol_SecondaryFire DualFire;
	local float BatteryToTransfer;
	local bool bTransferredBattery;

	MagAmmoRemaining = 0;

	for (I = Other.Inventory; I != None; I = I.Inventory)
	{
		if (Weapon_GRS9Pistol_Main(I) != None)
		{
			SingleFire = Weapon_GRS9Pistol_SecondaryFire(Weapon_GRS9Pistol_Main(I).FireMode[1]);
			
			if (SingleFire != None)
			{
				BatteryToTransfer = SingleFire.GRS9Battery;
				bTransferredBattery = True;
			}
				
			if (WeaponPickup(Pickup) != None)
			{
				WeaponPickup(Pickup).AmmoAmount[0] += Weapon(I).AmmoAmount(0);
			}
			else
			{
				OldAmmo = Weapon(I).AmmoAmount(0);
				bNoPickup = true;
			}

			MagAmmoRemaining = Weapon_GRS9Pistol_Main(I).MagAmmoRemaining;

			I.Destroyed();
			I.Destroy();

			break;
		}
	}

	if (KFWeaponPickup(Pickup) != None && Pickup.bDropped)
		MagAmmoRemaining += KFWeaponPickup(Pickup).MagAmmoRemaining;
	else
		MagAmmoRemaining += Class'Weapon_GRS9Pistol_Main'.Default.MagCapacity;

	// Recalculate magazine capacity with the dual Plus One bonus.
	UpdateMagCapacity(Other.PlayerReplicationInfo);

	MagAmmoRemaining = Clamp(MagAmmoRemaining, 0, MagCapacity);

	Super(Weapon).GiveTo(Other, Pickup);

	if (bTransferredBattery)
	{
		DualFire = GetGRS9SecondaryFire();

		if (DualFire != None)
			DualFire.GRS9Battery = BatteryToTransfer;
	}

	if (bNoPickup)
	{
		AddAmmo(OldAmmo, 0);
		Ammo[0].AmmoAmount = Clamp(Ammo[0].AmmoAmount, 0, MaxAmmo(0));
	}
}


//=============================================================================
// GRS9 SECONDARY FIRE
//=============================================================================

simulated function Weapon_GRS9DualPistol_SecondaryFire GetGRS9SecondaryFire()
{
	if (FireMode[1] == None)
		return None;

	return Weapon_GRS9DualPistol_SecondaryFire(FireMode[1]);
}


//=============================================================================
// GRS9 HUD
//=============================================================================

simulated function UpdateGRS9HUD()
{
	local Weapon_GRS9DualPistol_SecondaryFire GRS9Fire;

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire == None)
	{
		HUDWeaponBatteryValue = 0;
		HUDWeaponHeatValue = 0;
		return;
	}

	if (GRS9Fire.GRS9BatteryCapacity > 0.0)
		HUDWeaponBatteryValue = int(FClamp((GRS9Fire.GRS9Battery / GRS9Fire.GRS9BatteryCapacity) * 100.0, 0.0, 100.0));
	else
		HUDWeaponBatteryValue = 0;

	HUDWeaponHeatValue = int(FClamp(GRS9Fire.GRS9Heat * 100.0, 0.0, 100.0));
}

simulated function UpdateGRS9AmbientFX()
{
	local Weapon_GRS9DualPistol_SecondaryFire GRS9Fire;

	if (AmbientFX == None)
		return;

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire == None)
		return;

	AmbientFX.SetReadyIndicator(!GRS9Fire.IsFiring() && !GRS9Fire.bGRS9HeatCooling && GRS9Fire.GRS9Battery > 0.0);

	if (GRS9Fire.IsFiring())
	{
		AmbientFX.SetRedIndicator(2);
		AmbientFX.SetFireGlow(True);
	}
	else if (GRS9Fire.GRS9Battery < GRS9Fire.GRS9BatteryCapacity)
	{
		AmbientFX.SetRedIndicator(1);
		AmbientFX.SetFireGlow(False);
	}
	else
	{
		AmbientFX.SetRedIndicator(0);
		AmbientFX.SetFireGlow(False);
	}
}


//=============================================================================
// AMBIENT FX TUNING
//=============================================================================

simulated function RefreshGRS9AmbientFX()
{
	if (AmbientFX != None)
	{
		AmbientFX.Destroy();
		AmbientFX = None;
	}

	if (Instigator == None || !Instigator.IsLocallyControlled())
		return;

	AmbientFX = Spawn(class'Weapon_GRS9DualPistol_AmbientFX');

	if (AmbientFX != None)
	{
		AmbientFX.bHidden = True;

		class'BallisticEmitter'.static.ScaleEmitter(AmbientFX, DrawScale * 0.15);

		if (Hand < 0)
			AmbientFX.InvertY();

		UpdateGRS9AmbientFX();
	}
}


//=============================================================================
// MAGAZINE STATE
//=============================================================================

simulated function bool IsMagazineEmpty()
{
	return MagAmmoRemaining <= 0;
}


//=============================================================================
// DUAL FIRE ANIMATION
//=============================================================================

simulated function UpdateGRS9FireAnimations(int ClipAmmo)
{
	if (ClipAmmo == 1)
	{
		FireAnimLeft = 'FireLeftOpen';
		SightFireAnimLeft = 'SightFireLeftOpen';

		FireAnimRight = 'FireRight';
		SightFireAnimRight = 'SightFireRight';
	}
	else if (ClipAmmo == 2)
	{
		FireAnimLeft = 'FireLeft';
		SightFireAnimLeft = 'SightFireLeft';

		FireAnimRight = 'FireRightOpen';
		SightFireAnimRight = 'SightFireRightOpen';
	}
	else
	{
		FireAnimLeft = 'FireLeft';
		SightFireAnimLeft = 'SightFireLeft';

		FireAnimRight = 'FireRight';
		SightFireAnimRight = 'SightFireRight';
	}
}

simulated function PlayDualFireAnimation(bool bLeft)
{
	local BallisticInstantFire BIF;
	local int AmmoBeforeShot;

	BIF = BallisticInstantFire(FireMode[0]);

	if (BIF != None)
	{
		AmmoBeforeShot = MagAmmoRemaining;

		if (Role == ROLE_Authority)
			AmmoBeforeShot += BIF.AmmoPerFire;

		UpdateGRS9FireAnimations(AmmoBeforeShot);

		bLeft = (AmmoBeforeShot % 2) != 0;

		BIF.bLastDualFireLeft = bLeft;
	}

	Super.PlayDualFireAnimation(bLeft);
}


//=============================================================================
// ANIMATION SET
//=============================================================================

simulated function UpdateGRS9AnimationSet()
{
	//=========================================================================
	// IDLE
	//=========================================================================

	if (MagAmmoRemaining <= 0)
		IdleAnim = 'IdleOpen';
	else if (MagAmmoRemaining == 1)
		IdleAnim = 'IdleOpenRight';
	else
		IdleAnim = 'Idle';


	//=========================================================================
	// IDLE AIM
	//=========================================================================

	if (MagAmmoRemaining <= 0)
		IdleAimAnim = 'SightIdleOpen';
	else if (MagAmmoRemaining == 1)
		IdleAimAnim = 'SightIdleOpenRight';
	else
		IdleAimAnim = 'SightIdle';


	//=========================================================================
	// RELOAD
	//=========================================================================

	if (MagAmmoRemaining >= 37)
		ReloadAnim = 'ReloadRight';
	else if (MagAmmoRemaining >= 2)
		ReloadAnim = 'Reload';
	else if (MagAmmoRemaining == 1)
		ReloadAnim = 'ReloadEmptyRight';
	else
		ReloadAnim = 'ReloadEmpty';


	//=========================================================================
	// FIRE
	//=========================================================================

	UpdateGRS9FireAnimations(MagAmmoRemaining);


	//=========================================================================
	// SIGHT HIP
	//=========================================================================

	if (MagAmmoRemaining <= 0)
		SightHipAnim = 'SightHipOpen';
	else if (MagAmmoRemaining == 1)
		SightHipAnim = 'SightHipOpenRight';
	else
		SightHipAnim = 'SightHip';


	//=========================================================================
	// SIGHT IRONS
	//=========================================================================

	if (MagAmmoRemaining <= 0)
		SightIronsAnim = 'SightIronsOpen';
	else if (MagAmmoRemaining == 1)
		SightIronsAnim = 'SightIronsOpenRight';
	else
		SightIronsAnim = 'SightIrons';


	//=========================================================================
	// PULLOUT
	//=========================================================================

	if (MagAmmoRemaining <= 0)
		SelectAnim = 'PulloutOpen';
	else if (MagAmmoRemaining == 1)
		SelectAnim = 'PulloutOpenRight';
	else
		SelectAnim = 'Pullout';


	//=========================================================================
	// PUTAWAY
	//=========================================================================

	if (MagAmmoRemaining <= 0)
		PutDownAnim = 'PutawayOpen';
	else if (MagAmmoRemaining == 1)
		PutDownAnim = 'PutawayOpenRight';
	else
		PutDownAnim = 'Putaway';


	//=========================================================================
	// MELEE FIRE
	//=========================================================================

	if (MagAmmoRemaining <= 0)
		MeleeFireAnim = 'MeleeFireOpen';
	else if (MagAmmoRemaining == 1)
		MeleeFireAnim = 'MeleeFireOpenRight';
	else
		MeleeFireAnim = 'MeleeFire';


	//=========================================================================
	// MELEE PREP
	//=========================================================================

	if (MagAmmoRemaining <= 0)
		MeleePrepAnim = 'MeleePrepOpen';
	else if (MagAmmoRemaining == 1)
		MeleePrepAnim = 'MeleePrepOpenRight';
	else
		MeleePrepAnim = 'MeleePrep';

	if (MeleeFireMode != None)
	{
		MeleeFireMode.FireAnim = MeleeFireAnim;
		MeleeFireMode.PreFireAnim = MeleePrepAnim;
	}


	//=========================================================================
	// RELOAD RESUME
	//=========================================================================

	if (MagAmmoRemaining >= 37)
	{
		WeaponReloadResumeAnimation = 'ReloadResumeRight';
		WeaponReloadResumeAnimation2 = '';
	}
	else if (MagAmmoRemaining >= 2)
	{
		WeaponReloadResumeAnimation = 'ReloadResume';
		WeaponReloadResumeAnimation2 = 'ReloadResumeLeft';
	}
	else if (MagAmmoRemaining == 1)
	{
		WeaponReloadResumeAnimation = 'ReloadResumeRightOpen';
		WeaponReloadResumeAnimation2 = 'ReloadResumeLeft';
	}
	else
	{
		WeaponReloadResumeAnimation = 'ReloadResumeOpen';
		WeaponReloadResumeAnimation2 = 'ReloadResumeOpenLeft';
	}
}


//=============================================================================
// WEAPON TICK
//=============================================================================

simulated function WeaponTick(float dt)
{
	local Weapon_GRS9DualPistol_SecondaryFire GRS9Fire;

	Super.WeaponTick(dt);

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None)
		GRS9Fire.UpdateGRS9Laser(dt);

	if (GRS9Fire == None || !GRS9Fire.bGRS9LaserCharging || bBWThirdPersonCamera)
		DestroyGRS9LaserGlowFX();

	UpdateGRS9HUD();
	UpdateGRS9AmbientFX();
}


//=============================================================================
// ANIMATION END
//=============================================================================

simulated function AnimEnd(int Channel)
{
	local Weapon_GRS9DualPistol_SecondaryFire GRS9Fire;

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None && GRS9Fire.GRS9AnimEnd(Channel))
		return;

	Super.AnimEnd(Channel);

	//=========================================================================
	// DUAL FIRE IDLE UPDATE
	//=========================================================================

	if (Channel == DualFireLeftChannel || Channel == DualFireRightChannel)
	{
		if (!bDualFireLeftPlaying &&
			!bDualFireRightPlaying &&
			!bIsReloading &&
			!bBallisticReload &&
			!bBallisticReloadClipIn)
		{
			PlayIdle();
		}

		return;
	}
}


//=============================================================================
// IDLE
//=============================================================================

simulated function PlayIdle()
{
	UpdateGRS9AnimationSet();

	Super.PlayIdle();
}


//=============================================================================
// RELOAD
//=============================================================================

simulated function ClientReload()
{
	UpdateGRS9AnimationSet();

	Super.ClientReload();
}


//=============================================================================
// RELOAD
//=============================================================================

exec function ReloadMeNow()
{
	if (bIsReloading || bBallisticReload || bBallisticReloadClipIn)
		return;

	UpdateGRS9AnimationSet();

	Super.ReloadMeNow();
}


//=============================================================================
// AIMING
//=============================================================================

simulated function ZoomIn(bool bAnimateTransition)
{
	Super.ZoomIn(bAnimateTransition);

	UpdateGRS9AnimationSet();

	if (SightIronsAnim != '' && HasAnim(SightIronsAnim))
		PlayAnim(SightIronsAnim, 1.0, 0.1);
}

simulated function ZoomOut(bool bAnimateTransition)
{
	local float AnimLength;
	local float AnimSpeed;

	Super.ZoomOut(false);

	UpdateGRS9AnimationSet();

	AnimLength = GetAnimDuration(SightHipAnim, 1.0);

	if (ZoomTime > 0 && AnimLength > 0)
		AnimSpeed = AnimLength / ZoomTime;
	else
		AnimSpeed = 1.0;

	if (SightHipAnim != '' && HasAnim(SightHipAnim))
		PlayAnim(SightHipAnim, AnimSpeed, 0.1);
}


//=============================================================================
// BRING UP
//=============================================================================

simulated function BringUp(optional Weapon PrevWeapon)
{
	local Weapon_GRS9DualPistol_SecondaryFire GRS9Fire;

	UpdateGRS9AnimationSet();

	Super.BringUp(PrevWeapon);

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None)
		GRS9Fire.GRS9RechargeDelay = GRS9Fire.GRS9RechargeDelayTime;

	bShowHUDWeaponBattery = True;
	bShowHUDWeaponHeat = True;

	RefreshGRS9AmbientFX();

	UpdateGRS9AmbientFX();
	UpdateGRS9HUD();
	UpdateGRS9AnimationSet();
}


//=============================================================================
// PUT DOWN
//=============================================================================

simulated function bool PutDown()
{
	local Weapon_GRS9DualPistol_SecondaryFire GRS9Fire;
	local bool bPutDown;

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None)
		GRS9Fire.ResetGRS9Laser();

	UpdateGRS9AnimationSet();

	bPutDown = Super.PutDown();

	if (bPutDown)
	{
		bShowHUDWeaponBattery = False;
		bShowHUDWeaponHeat = False;

		if (AmbientFX != None)
		{
			AmbientFX.Destroy();
			AmbientFX = None;
		}

		DestroyGRS9LaserGlowFX();
	}

	return bPutDown;
}


//=============================================================================
// FIRST PERSON RENDERING
//=============================================================================

simulated event RenderOverlays(Canvas C)
{
	local Weapon_GRS9DualPistol_SecondaryFire GRS9Fire;
	local Coords AmbientCoords;
	local Rotator AmbientRot;

	Super.RenderOverlays(C);

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None)
		GRS9Fire.DrawGRS9Laser(C);

	if (!bBWThirdPersonCamera && ClientState != WS_Hidden && !IsInState('Lowered'))
	{
		AmbientCoords = GetBoneCoords('tip2');

		if (Hand < 0)
			AmbientRot = OrthoRotation(AmbientCoords.XAxis, -AmbientCoords.YAxis, AmbientCoords.ZAxis);
		else
			AmbientRot = OrthoRotation(AmbientCoords.XAxis, AmbientCoords.YAxis, AmbientCoords.ZAxis);

		//=========================================================
		// AMBIENT FX
		//=========================================================

		if (AmbientFX != None)
		{
			AmbientFX.SetLocation(AmbientCoords.Origin);
			AmbientFX.SetRotation(AmbientRot);

			C.DrawActor(AmbientFX, False, False, DisplayFOV);
		}

		//=========================================================
		// LASER CHARGE GLOW FX
		//=========================================================

		if (GRS9Fire != None && GRS9Fire.bGRS9LaserCharging)
		{
			if (LaserGlowFX == None)
			{
				LaserGlowFX = Spawn(class'Weapon_GRS9DualPistol_LaserGlowFX');

				if (LaserGlowFX != None)
				{
					LaserGlowFX.bHidden = True;

					if (CurrentWeaponMode == 2)
						class'BallisticEmitter'.static.ScaleEmitter(LaserGlowFX, DrawScale * 0.5);
					else
						class'BallisticEmitter'.static.ScaleEmitter(LaserGlowFX, DrawScale * 0.3);

					if (Hand < 0)
						LaserGlowFX.InvertY();
				}
			}

			if (LaserGlowFX != None)
			{
				LaserGlowFX.SetLocation(AmbientCoords.Origin);
				LaserGlowFX.SetRotation(AmbientRot);

				C.DrawActor(LaserGlowFX, False, False, DisplayFOV);
			}
		}
	}
}


//=============================================================================
// CONVERT WORLD FOV TO WEAPON DISPLAY FOV
//=============================================================================

simulated function vector ConvertFOVs(vector InVec, float InFOV, float OutFOV, float Distance)
{
	local vector ViewLoc, OutVec, Dir, X, Y, Z;
	local rotator ViewRot;

	ViewLoc = Instigator.Location + Instigator.EyePosition();
	ViewRot = Instigator.GetViewRotation();

	Dir = InVec - ViewLoc;

	GetAxes(ViewRot, X, Y, Z);

	OutVec.X = Distance / tan(OutFOV * PI / 360);
	OutVec.Y = (Dir dot Y) * (Distance / tan(InFOV * PI / 360)) / (Dir dot X);
	OutVec.Z = (Dir dot Z) * (Distance / tan(InFOV * PI / 360)) / (Dir dot X);

	OutVec = OutVec >> ViewRot;

	return OutVec + ViewLoc;
}


//=============================================================================
// GRS9 LASER GLOW FX
//=============================================================================

simulated function DestroyGRS9LaserGlowFX()
{
	if (LaserGlowFX != None)
	{
		LaserGlowFX.Destroy();
		LaserGlowFX = None;
	}
}

simulated function Destroyed()
{
	if (AmbientFX != None)
	{
		AmbientFX.Destroy();
		AmbientFX = None;
	}

	DestroyGRS9LaserGlowFX();

	Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	FireModeClass(0)=Class'BW_WD004_KF.Weapon_GRS9DualPistol_PrimaryFire'
	FireModeClass(1)=Class'BW_WD004_KF.Weapon_GRS9DualPistol_SecondaryFire'
	MeleeFireClass=Class'BW_WD004_KF.Weapon_GRS9DualPistol_MeleeFire'
	PickupClass=Class'BW_WD004_KF.Weapon_GRS9DualPistol_Pickup'
	AttachmentClass=Class'BW_WD004_KF.Weapon_GRS9DualPistol_Attachment'

	HUDWeaponBatteryIcon=Texture'BWKF_WD004_GRS9_T.Icons.Hud_Battery'
	HUDWeaponHeatIcon=Texture'BWKF_WD004_GRS9_T.Icons.Hud_Heat'

	SelectSoundRef="BWKF_WD004_GRS9_SN.GRS9.Glk-Pullout"
	PulloutSound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	PutAwaySound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	SlideInSound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-Slide')
	ClipOutSound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-ClipOut',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
	ClipHitSound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-ClipIn')
	ClipInSound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-ClipHit')

	WeaponReloadAnim=Reload_Single9mm
	ItemName="Dual GRS-9 Pistols"
	Description="The GRS9 from Drake & Co. is used primarily by inner core planets for law enforcement purposes. The additional laser unit adds an alternative attack to the GRS9. The laser unit can be held down, for varying amount of time depending on the charge, releasing a searing beam upon enemies. This drains the rechargeable battery however, which must be left to replenish when empty."

	MagCapacity=36

	Mesh=Mesh'BWKF_WD004_GRS9_A.GRS9Dual_FP_Mesh'

	WeaponModes(0)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)
	WeaponModes(1)=(ModeName="Laser: Quick Charge",ModeID="WM_FullAuto")
	WeaponModes(2)=(ModeName="Laser: Overcharge",ModeID="WM_FullAuto")
	CurrentWeaponMode=1

	Priority=8
	InventoryGroup=2
	GroupOffset=14
	Weight=8.000000
	bModeZeroCanDryFire=True
	SellValue=600
	bPlusOne=True

	PlayerIronSightFOV=65
	ZoomTime=0.25
	FastZoomOutTime=0.15
	bHasAimingMode=True

	HudImage=Texture'BWKF_WD004_GRS9_T.Icons.MedIcon_GRS9Dual_Unselected'
	SelectedHudImage=Texture'BWKF_WD004_GRS9_T.Icons.MedIcon_GRS9Dual_Selected'
	TraderInfoTexture=Texture'BWKF_WD004_GRS9_T.Icons.MedIcon_GRS9Dual'

	WeaponInertiaADSScale=0.01
	BobDamping=0.4

	SightOffset=(X=15.000000)
	PlayerViewOffset=(X=10.000000,Y=-1.000000,Z=-6.000000)
	SightFXClass=Class'BW_WD004_KF.Weapon_GRS9DualPistol_SightLEDs'
	SightFXBone="Slide"

	bDualWeapon=True
	LeftSightFXClass=Class'BW_WD004_KF.Weapon_GRS9DualPistol_SightLEDs'
	LeftSightFXBone="Slide-2"
}