class Weapon_GRS9DualPistol_LaserImpactManager extends BCImpactManager;

var float GRS9EffectScale;

simulated function SpawnEffects(int HitSurfaceType, vector Norm, optional byte Flags)
{
	local Actor HitEffect;

	if (Level.NetMode == NM_DedicatedServer)
		return;

	//=========================================================
	// LASER IMPACT EFFECT
	//=========================================================

	if (HitEffects.Length > 0 && (Flags & HF_NoEffects) == 0)
	{
		if (HitSurfaceType >= HitEffects.Length)
			HitEffect = Spawn(HitEffects[0], Owner,, Location + EffectBackOff * Norm, Rotation);
		else if (HitEffects[HitSurfaceType] != None)
			HitEffect = Spawn(HitEffects[HitSurfaceType], Owner,, Location, Rotation);

		if (Weapon_GRS9DualPistol_LaserImpactEffects(HitEffect) != None)
			Weapon_GRS9DualPistol_LaserImpactEffects(HitEffect).SetGRS9EffectScale(GRS9EffectScale);
	}

	//=========================================================
	// DECALS
	//=========================================================

	if (HitDecals.Length > 0 && (Flags & HF_NoDecals) == 0)
	{
		if (HitSurfaceType >= HitDecals.Length)
			Spawn(HitDecals[0], Owner,, Location, Rotator(-Norm));
		else if (HitDecals[HitSurfaceType] != None)
			Spawn(HitDecals[HitSurfaceType], Owner,, Location, Rotator(-Norm));
	}

	//=========================================================
	// SOUNDS
	//=========================================================

	if (HitSounds.Length > 0 && (Flags & HF_NoSounds) == 0)
	{
		if (HitSurfaceType >= HitSounds.Length)
			PlaySound(HitSounds[0], SLOT_Interact);
		else if (HitSounds[HitSurfaceType] != None)
			PlaySound(HitSounds[HitSurfaceType], SLOT_Interact);
	}
}

defaultproperties
{
	HitEffects(0)=Class'BW_WD004_KF.Weapon_GRS9DualPistol_LaserImpactEffects'
	HitDecals(0)=Class'BW_WD004_KF.Weapon_GRS9DualPistol_LaserAD'
	HitSounds(0)=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-Impact'
	GRS9EffectScale=1.0
}