class BallisticPickup extends KFWeaponPickup;

var() int SecondaryAmmoCost;

//=============================================================================
// ATELIER PREVIEW
//=============================================================================

var() StaticMesh AtelierMesh;
var() float AtelierMeshScale;

//=============================================================================
// Camo Index
//=============================================================================

var byte PickupCamo;
var bool bForcePickupCamo;
var byte PickupPreferenceCamo;
var byte PickupPreferenceRandom;
var bool bHadPickupPreference;

replication
{
    reliable if (Role == ROLE_Authority)
        PickupCamo;
}

function InitDroppedPickupFor(Inventory Inv)
{
    local BallisticWeapon BW;
    local BW_PlayerReplicationInfo BWPRI;

    Super.InitDroppedPickupFor(Inv);

    BW = BallisticWeapon(Inv);

    if (BW == None)
        return;

    PickupCamo = BW.CurrentCamo;

    BWPRI = BW_PlayerReplicationInfo(BW.Instigator.PlayerReplicationInfo);

    if (BWPRI != None)
    {
        bHadPickupPreference = BWPRI.GetWeaponCamoPreference(
            string(BW.Class.Name),
            PickupPreferenceCamo,
            PickupPreferenceRandom
        );
    }

    ApplyPickupCamoMaterials();
}

simulated event PostNetReceive()
{
    Super.PostNetReceive();

    ApplyPickupCamoMaterials();
}

simulated function ApplyPickupCamoMaterials()
{
    local int i;
    local int MaterialIndex;
    local Material CamoMaterial;
    local class<BallisticWeapon> WeaponClass;
    local class<BW_Camo> CamoClass;

    if (Level.NetMode == NM_DedicatedServer)
        return;

    WeaponClass = class<BallisticWeapon>(InventoryType);

    if (WeaponClass == None)
        return;

    if (PickupCamo >= WeaponClass.default.CamoClasses.Length)
        return;

    CamoClass = class<BW_Camo>(
        WeaponClass.default.CamoClasses[PickupCamo]);

    if (CamoClass == None)
        return;

    for (i = 0; i < CamoClass.default.PickupMaterials.Length; i++)
    {
        MaterialIndex = CamoClass.default.PickupMaterials[i].MaterialIndex;

        if (MaterialIndex < 0)
            continue;

        if (MaterialIndex >= Skins.Length)
            Skins.Length = MaterialIndex + 1;

        if (CamoClass.default.PickupMaterials[i].MaterialReference == "")
            continue;

        CamoMaterial = Material(DynamicLoadObject(
            CamoClass.default.PickupMaterials[i].MaterialReference,
            class'Material',
            true
        ));

        if (CamoMaterial == None)
            continue;

        Skins[MaterialIndex] = CamoMaterial;
    }
}

function Inventory SpawnCopy(Pawn Other)
{
    local Inventory Copy;
    local BallisticWeapon BW;
    local BW_PlayerReplicationInfo BWPRI;
    local byte CurrentPreferenceCamo;
    local byte CurrentPreferenceRandom;
    local bool bHasCurrentPreference;
    local bool bPreferenceChanged;

    if (Inventory != None)
    {
        Copy = Inventory;
        Inventory = None;
    }
    else
        Copy = Spawn(InventoryType, Other,,, rot(0,0,0));

    if (Copy == None)
        return None;

    BW = BallisticWeapon(Copy);

    if (BW != None && (bDropped || bForcePickupCamo))
    {
        if (bDropped)
        {
            BWPRI = BW_PlayerReplicationInfo(Other.PlayerReplicationInfo);

            if (BWPRI != None)
            {
                bHasCurrentPreference = BWPRI.GetWeaponCamoPreference(
                    string(BW.Class.Name),
                    CurrentPreferenceCamo,
                    CurrentPreferenceRandom
                );
            }

            bPreferenceChanged = (bHasCurrentPreference != bHadPickupPreference);

            if (bHasCurrentPreference && bHadPickupPreference)
            {
                if (CurrentPreferenceCamo != PickupPreferenceCamo
                    || CurrentPreferenceRandom != PickupPreferenceRandom)
                {
                    bPreferenceChanged = true;
                }
            }

            if (bPreferenceChanged && bHasCurrentPreference)
            {
                if (CurrentPreferenceRandom != 0)
                    BW.SelectRandomCamo();
                else
                    BW.RestorePickupCamo(CurrentPreferenceCamo);
            }
            else
                BW.RestorePickupCamo(PickupCamo);
        }
        else
            BW.RestorePickupCamo(PickupCamo);
    }

    Copy.GiveTo(Other, self);

    return Copy;
}


defaultproperties
{
    SecondaryAmmoCost=20

    AtelierMeshScale=1.0
}