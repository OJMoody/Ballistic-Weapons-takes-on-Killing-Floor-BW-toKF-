class BW_WelderUseInteraction extends Interaction;

//=============================================================================
// VARIABLES
//=============================================================================

var float WelderUseTime;
var bool bTriggered;

//=============================================================================
// INPUT
//=============================================================================

function bool KeyEvent(out EInputKey Key, out EInputAction Action, float Delta)
{
    local BW_KFPlayerController BWPC;
    local BallisticWeapon BW;

    //=============================================================
    // WELDER USE - PRESERVE EXISTING BEHAVIOUR
    //=============================================================

    if (Key == IK_E)
    {
        if (ViewportOwner == None)
            return false;

        BWPC = BW_KFPlayerController(ViewportOwner.Actor);

        if (BWPC == None)
            return false;

        if (Action == IST_Press)
        {
            if (!BWPC.bWelderUseHeld)
            {
                BWPC.bWelderUseHeld = true;
                WelderUseTime = 0.0;
                bTriggered = false;
            }
        }
        else if (Action == IST_Release)
        {
            BWPC.bWelderUseHeld = false;
            WelderUseTime = 0.0;
            bTriggered = false;
        }

        return false;
    }

	//=============================================================
    // WEAPON VENTING
    //=============================================================

    if (Key == IK_R)
    {
        if (ViewportOwner == None)
            return false;

        BWPC = BW_KFPlayerController(ViewportOwner.Actor);

        if (BWPC == None || BWPC.Pawn == None)
            return false;

        BW = BallisticWeapon(BWPC.Pawn.Weapon);

        if (BW == None || !BW.CanVent())
            return false;

        if (Action == IST_Press)
			BW.HandleVentInput(true);
		else if (Action == IST_Release)
			BW.HandleVentInput(false);

        return true;
    }

    //=============================================================
    // CUSTOM CONTROLS
    //=============================================================

    if (ViewportOwner == None)
        return false;

    BWPC = BW_KFPlayerController(ViewportOwner.Actor);

    if (BWPC == None || !BWPC.bUseCustomControls)
        return false;

    // Weapon Mode
    if (BWPC.CustomWeaponModeKey != 0
        && Key == BWPC.CustomWeaponModeKey)
    {
        if (Action == IST_Press)
        {
            BW = BallisticWeapon(BWPC.Pawn.Weapon);

            if (BW != None)
                BW.SwitchWeaponMode();
        }

        return true;
    }
	
	// Melee Fire
    if (BWPC.CustomMeleeFireKey != 0
        && Key == BWPC.CustomMeleeFireKey)
    {
        if (BWPC.Pawn != None)
        {
            BW = BallisticWeapon(BWPC.Pawn.Weapon);

            if (BW != None)
            {
                if (Action == IST_Press)
					BW.HandleVentInput(true);
				else if (Action == IST_Release)
					BW.HandleVentInput(false);
            }
        }

        return true;
    }

    return false;
}

//=============================================================================
// TICK
//=============================================================================

function Tick(float DeltaTime)
{
    local BW_KFPlayerController BWPC;

    if (ViewportOwner == None)
        return;

    BWPC = BW_KFPlayerController(ViewportOwner.Actor);

    if (BWPC == None || !BWPC.bWelderUseHeld || bTriggered)
        return;

    WelderUseTime += DeltaTime;

    if (WelderUseTime >= 0.5)
    {
        bTriggered = true;
        BWPC.ServerTrySelectWD200();
    }
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    bActive=True
    bRequiresTick=True
    bVisible=False
    bNativeEvents=False
}