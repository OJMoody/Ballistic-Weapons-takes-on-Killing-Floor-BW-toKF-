class Weapon_GRS9DualPistol_PrimaryFire extends BallisticInstantFire;


//=============================================================================
// FIRE ANIMATION
//=============================================================================

function PlayFiring()
{
	if (Weapon.Level.NetMode == NM_Client)
		bSkipFireAnimation = true;

	Super.PlayFiring();

	bSkipFireAnimation = false;
}


//=============================================================================
// DUAL FIRE ANIMATION
//=============================================================================

event ModeDoFire()
{
	local Weapon_GRS9DualPistol_Main GRS9;
	local name GRS9FireAnim;
	local int FireChannel;

	GRS9 = Weapon_GRS9DualPistol_Main(Weapon);

	if (GRS9 != None && AllowFire())
	{
		if (GRS9.Role == ROLE_Authority)
		{
			if ((GRS9.MagAmmoRemaining % 2) == 0)
			{
				FireChannel = 2;

				if (GRS9.bAimingRifle)
					GRS9FireAnim = GRS9.GetDualSightFireAnim(false);
				else
					GRS9FireAnim = GRS9.GetDualFireAnim(false);
			}
			else
			{
				FireChannel = 1;

				if (GRS9.bAimingRifle)
					GRS9FireAnim = GRS9.GetDualSightFireAnim(true);
				else
					GRS9FireAnim = GRS9.GetDualFireAnim(true);
			}

			GRS9.ClientPlayFireAnimation(GRS9FireAnim, FireAnimRate, TweenTime, FireChannel);
		}
	}

	Super.ModeDoFire();
}


//=============================================================================
// RESET BURST
//=============================================================================

simulated function ResetBurst()
{
	BurstCount = 0;
	bBurstComplete = false;
	bBurstMode = false;
	bWaitForRelease = false;
	bNowWaiting = false;
}


defaultproperties
{
	DamageType=Class'KFMod.DamTypeMP5M'
	DamageMin=40
	DamageMax=50
	Momentum=10000.000000
	bPawnRapidFireAnim=True
	bAttachSmokeEmitter=True
	TransientSoundVolume=1.8
	FireSound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-Fire'
	StereoFireSoundRef="BWKF_WD004_GRS9_SN.GRS9.Glk-Fire"
	NoAmmoSound=Sound'KF_9MMSnd.9mm_DryFire'
	FireForce="AssaultRifleFire"
	FireRate=0.07
	RecoilRate=0.025
	maxVerticalRecoilAngle=400
	maxHorizontalRecoilAngle=100
	TweenTime=0.025
	AmmoClass=Class'BW_WD004_KF.Weapon_GRS9DualPistol_Ammo'
	AmmoPerFire=1
	BotRefireRate=0.350000
	FlashEmitterClass=Class'BW_WD004_KF.Weapon_GRS9DualPistol_FlashEmitter'
	aimerror=30.000000
	Spread=0.015000
	SpreadStyle=SS_Random
	bWaitForRelease=False
	ShakeOffsetMag=(X=6.0,Y=3.0,Z=10.0)
	ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
	ShakeOffsetTime=2.0
	ShakeRotMag=(X=75.0,Y=75.0,Z=250.0)
	ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
	ShakeRotTime=3.0
	BrassClass=Class'BW_WD004_KF.Weapon_GRS9DualPistol_Brass'
	bRandomPitchFireSound=False
}