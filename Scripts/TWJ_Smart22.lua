-- TaiheWuji offline 0.9.25. All positions are absolute map cells after expansion.
local M=GameMain:NewMod("TWJ_Smart22")
local X=CS.XiaWorld
local defs={{"Wall","Item_JadeBlock",3},{"Door","Item_JadeBlock",3},{"Bed","Item_DarksteelBlock",3},{"Building_SmallVase","Item_JadeBlock",3},{"Building_ItemShelf","Item_LingCrystalBlock",3},{"Door","Item_JadeBlock",2},{"MedicineTable","Item_DarksteelBlock",3},{"StreetLight","Item_JadeBlock",3},{"HandWorkTable","Item_DarksteelBlock",3},{"PuppetPlace",nil,3},{"Table","Item_DarksteelBlock",3},{"Door","Item_JadeBlock",4},{"Kitchen","Item_DarksteelBlock",3},{"CalligraphyTable","Item_DarksteelBlock",3},{"Building_Screen1","Item_JadeBlock",3},{"Building_BookShelf","Item_JadeBlock",3},{"GuzhengTable","Item_DarksteelBlock",3},{"GoTable","Item_DarksteelBlock",3},{"CageShelf","Item_DarksteelBlock",3},{"Wall","Item_LingCrystalBlock",3},{"Door","Item_LingCrystalBlock",3},{"Building_MagicCushion","Item_LingCrystalBlock",3},{"StreetLight","Item_LingCrystalBlock",3},{"Building_BookShelf","Item_LingCrystalBlock",3},{"Building_SmallVase","Item_LingCrystalBlock",3},{"Building_StoneLion","Item_LingCrystalBlock",3},{"FengShui","Item_DarksteelBlock",3},{"StoneMaker","Item_DarksteelBlock",3},{"Door","Item_LingCrystalBlock",1},{"RefiningCushion","Item_DarksteelBlock",3},{"DanStove","Item_DarksteelBlock",3},{"Building_SacrificialTable","Item_DarksteelBlock",3},{"Building_BookShelf_CangJing","Item_LingCrystalBlock",3},{"Building_StoneLion","Item_JadeBlock",3},{"Wall","Item_DarksteelBlock",3},{"Door","Item_DarksteelBlock",4},{"CalligraphyTable","Item_RoughWoodBlock",3},{"Building_SmallVase","Item_DarksteelBlock",3}}
local rooms={{30,47,7,7,1,2,3,0,3,1,4,3,5,4,4,2,4,4,4,4,5,1,1,5,5,1},{24,47,5,7,1,6,4,3,7,2,4,4,3,4,5,1,1},{26,100,7,7,1,2,3,0,5,1,3,5,1,5,5,3,3,5,3,5,5,5,3,5,5,5,8,1,1,8,5,1},{78,26,9,7,1,6,8,3,9,2,4,9,5,4,4,1,4,4,7,4,10,2,1,10,4,1,10,6,1},{21,26,9,7,1,2,4,0,11,2,3,11,6,3,4,1,4,4,7,4,8,1,1,8,7,1,4,1,5,4,7,5},{12,26,7,7,1,12,0,3,13,3,3,4,2,4,4,5,4,8,1,1},{89,100,7,7,1,6,6,3,14,2,4,14,5,4,4,3,4,4,4,3,5,1,1,5,4,1},{39,47,9,7,1,2,4,0,11,4,3,4,3,4,4,5,4,5,1,4,5,7,4,8,1,1,8,7,1},{7,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{18,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{29,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{58,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{88,55,11,9,1,2,5,0,8,1,7,8,9,7,17,3,6,17,8,6,18,3,4,18,8,4,19,3,2,19,8,2,4,1,5,4,9,5,4,2,3,4,8,3},{67,34,15,15,20,21,7,0,22,7,7,5,7,9,23,1,1,24,1,2,24,1,3,23,1,4,24,1,5,24,1,9,23,1,10,24,1,11,24,1,12,23,1,13,24,2,1,23,2,2,25,2,3,25,2,4,26,2,5,26,2,9,25,2,10,25,2,11,23,2,12,24,2,13,24,3,1,25,3,2,25,3,12,24,3,13,23,4,1,25,4,2,25,4,12,23,4,13,24,5,1,26,5,2,26,5,12,24,5,13,24,9,1,26,9,2,26,9,12,24,9,13,23,10,1,25,10,2,25,10,12,23,10,13,24,11,1,25,11,2,25,11,12,24,11,13,24,12,1,23,12,2,25,12,3,25,12,4,26,12,5,26,12,9,25,12,10,25,12,11,23,12,12,24,12,13,23,13,1,24,13,2,24,13,3,23,13,4,24,13,5,24,13,9,23,13,10,24,13,11,24,13,12,23,13,13},{42,35,9,9,1,2,4,0,27,4,4,4,2,4,4,5,4,8,1,1,8,7,1,4,1,7,4,7,7,4,1,2,4,7,2},{32,26,9,7,1,2,4,0,3,1,2,3,1,5,3,3,2,3,3,5,3,5,2,3,5,5,3,7,2,3,7,5,4,1,3,4,7,3},{68,26,9,7,1,6,8,3,9,2,4,28,5,4,4,1,4,4,7,4},{89,26,7,7,20,29,3,6,5,1,5,5,5,5,25,1,1,25,5,1,25,1,2,25,5,2},{84,35,9,11,1,6,8,5,30,4,5,4,2,5,4,6,5,8,1,2,8,7,2},{95,35,9,11,1,6,8,5,31,3,5,4,1,5,4,6,5,8,1,2,8,7,2,4,1,1,4,7,1,4,1,9,4,7,9,4,1,8,4,7,8},{38,55,11,9,1,2,5,0,32,5,5,4,3,5,4,7,5,8,1,1,8,9,1,4,1,7,4,9,7,4,1,2,4,9,2,4,1,6,4,9,6},{24,55,11,9,1,2,5,0,3,2,5,3,8,5,4,3,5,4,7,5,11,5,3,8,1,1,8,9,1,4,1,7,4,9,7,4,1,2,4,9,2,4,1,6,4,9,6},{18,35,11,11,20,21,5,0,5,2,3,5,2,7,5,4,3,5,4,7,5,6,3,5,6,7,5,8,3,5,8,7,8,1,1,8,9,1,25,1,9,25,9,9,25,1,2,25,9,2,25,1,8,25,9,8,25,2,1,25,8,1,25,2,9,25,8,9},{30,35,11,11,20,21,5,0,8,1,1,33,1,3,33,1,5,33,1,7,33,1,9,33,2,3,33,2,5,33,2,7,33,2,9,33,3,3,33,3,5,33,3,7,33,3,9,33,4,3,33,4,5,33,4,7,33,4,9,33,6,3,33,6,5,33,6,7,33,6,9,33,7,3,33,7,5,33,7,7,33,7,9,33,8,3,33,8,5,33,8,7,33,8,9,8,9,1,33,9,3,33,9,5,33,9,7,33,9,9},{7,35,9,9,20,29,4,8,5,1,2,5,1,5,5,3,2,5,3,5,5,5,2,5,5,5,5,7,2,5,7,5,8,1,7,8,7,7},{107,35,9,9,20,29,4,8,5,1,2,5,1,5,5,3,2,5,3,5,5,5,2,5,5,5,5,7,2,5,7,5,8,1,7,8,7,7},{7,48,15,15,20,21,7,0,5,3,4,5,3,10,5,5,4,5,5,10,5,9,4,5,9,10,5,11,4,5,11,10,34,4,2,34,10,2,8,1,7,8,13,7,25,1,1,25,13,1,25,1,13,25,13,13,25,1,2,25,13,2,25,1,12,25,13,12,25,2,1,25,12,1,25,2,13,25,12,13,25,1,3,25,13,3,25,1,11,25,13,11,25,3,1,25,11,1,25,3,13,25,11,13,25,1,4,25,13,4,25,1,10,25,13,10,25,4,1,25,10,1,25,4,13,25,10,13},{101,48,15,15,20,29,7,14,5,2,3,5,2,6,5,2,9,5,2,12,5,4,3,5,4,6,5,4,9,5,4,12,5,6,3,5,6,6,5,6,9,5,6,12,5,8,3,5,8,6,5,8,9,5,8,12,5,10,3,5,10,6,5,10,9,5,10,12,5,12,3,5,12,6,5,12,9,5,12,12,8,1,1,8,13,1,25,1,13,25,13,13,25,1,2,25,13,2,25,1,12,25,13,12,25,2,1,25,12,1,25,2,13,25,12,13,25,1,3,25,13,3,25,1,11,25,13,11},{74,55,11,9,20,21,5,0,22,5,4,8,1,1,8,9,1,15,2,6,15,7,6,25,1,7,25,9,7,25,1,2,25,9,2,25,1,6,25,9,6,25,2,1,25,8,1},{51,50,21,13,20,21,10,0,22,10,8,15,7,10,15,12,10,34,6,2,34,14,2,8,2,2,8,2,6,8,2,10,8,18,2,8,18,6,8,18,10,5,5,5,5,5,8,5,15,5,5,15,8,25,1,1,25,19,1,25,1,11,25,19,11,25,1,2,25,19,2,25,1,10,25,19,10,25,2,1,25,18,1,25,2,11,25,18,11,25,1,3,25,19,3,25,1,9,25,19,9,25,3,1,25,17,1,25,3,11,25,17,11,25,1,4,25,19,4,25,1,8,25,19,8,25,4,1,25,16,1,25,4,11,25,16,11,25,1,5,25,19,5,25,1,7,25,19,7},{28,111,9,9,20,21,4,0,5,1,5,5,7,5,5,1,3,5,7,3,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2},{39,111,9,9,20,21,4,0,5,1,5,5,7,5,5,1,3,5,7,3,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2},{36,100,9,9,20,21,4,0,5,1,5,5,7,5,5,1,3,5,7,3,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2},{78,100,9,9,20,21,4,0,22,4,4,5,1,4,5,7,4,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2,25,1,6,25,7,6},{75,111,9,9,20,21,4,0,22,4,4,5,1,4,5,7,4,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2,25,1,6,25,7,6},{86,111,9,9,20,21,4,0,22,4,4,5,1,4,5,7,4,8,1,1,8,7,1,15,3,7,25,1,7,25,7,7,25,1,2,25,7,2,25,1,6,25,7,6},{11,69,13,13,20,21,6,0,5,5,8,5,6,8,5,7,8,5,4,6,5,8,6,5,4,5,5,8,5,5,7,4,5,5,4,25,1,1,25,11,1,25,1,11,25,11,11,25,1,2,25,11,2,25,1,10,25,11,10,25,2,1,25,10,1,25,2,11,25,10,11,25,1,3,25,11,3,25,1,9,25,11,9,25,3,1,25,9,1,25,3,11,25,9,11},{33,69,13,13,20,21,6,0,5,5,8,5,6,8,5,7,8,5,4,6,5,8,6,5,4,5,5,8,5,5,7,4,5,5,4,25,1,1,25,11,1,25,1,11,25,11,11,25,1,2,25,11,2,25,1,10,25,11,10,25,2,1,25,10,1,25,2,11,25,10,11,25,1,3,25,11,3,25,1,9,25,11,9,25,3,1,25,9,1,25,3,11,25,9,11},{55,69,13,13,20,21,6,0,5,5,8,5,6,8,5,7,8,5,4,6,5,8,6,5,4,5,5,8,5,5,7,4,5,5,4,25,1,1,25,11,1,25,1,11,25,11,11,25,1,2,25,11,2,25,1,10,25,11,10,25,2,1,25,10,1,25,2,11,25,10,11,25,1,3,25,11,3,25,1,9,25,11,9,25,3,1,25,9,1,25,3,11,25,9,11},{77,69,13,13,20,21,6,0,5,5,8,5,6,8,5,7,8,5,4,6,5,8,6,5,4,5,5,8,5,5,7,4,5,5,4,25,1,1,25,11,1,25,1,11,25,11,11,25,1,2,25,11,2,25,1,10,25,11,10,25,2,1,25,10,1,25,2,11,25,10,11,25,1,3,25,11,3,25,1,9,25,11,9,25,3,1,25,9,1,25,3,11,25,9,11},{99,69,13,13,20,21,6,0,5,5,8,5,6,8,5,7,8,5,4,6,5,8,6,5,4,5,5,8,5,5,7,4,5,5,4,25,1,1,25,11,1,25,1,11,25,11,11,25,1,2,25,11,2,25,1,10,25,11,10,25,2,1,25,10,1,25,2,11,25,10,11,25,1,3,25,11,3,25,1,9,25,11,9,25,3,1,25,9,1,25,3,11,25,9,11},{51,95,21,21,20,21,10,0,22,10,16,5,9,15,5,9,16,5,9,17,5,10,17,5,11,15,5,11,16,5,11,17,22,4,10,5,3,9,5,3,10,5,3,11,5,4,11,5,5,9,5,5,10,5,5,11,22,16,10,5,15,9,5,15,10,5,15,11,5,16,11,5,17,9,5,17,10,5,17,11,22,10,10,5,9,9,5,9,10,5,9,11,5,10,11,5,11,9,5,11,10,5,11,11,22,10,4,5,9,3,5,9,4,5,9,5,5,10,5,5,11,3,5,11,4,5,11,5,25,1,1,25,19,1,25,1,19,25,19,19,25,1,2,25,19,2,25,1,18,25,19,18,25,2,1,25,18,1,25,2,19,25,18,19,25,1,3,25,19,3,25,1,17,25,19,17,25,3,1,25,17,1,25,3,19,25,17,19,25,1,4,25,19,4,25,1,16,25,19,16,25,4,1,25,16,1,25,4,19,25,16,19,25,1,5,25,19,5,25,1,15,25,19,15,25,5,1,25,15,1,25,5,19,25,15,19,25,1,6,25,19,6,25,1,14,25,19,14,25,6,1,25,14,1},{40,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{73,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{84,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{95,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{106,87,7,7,1,2,3,0,3,2,4,4,1,4,4,4,2,8,5,1,5,5,4,15,1,1,16,4,4},{98,26,9,7,1,2,4,0,3,1,2,3,1,5,3,3,2,3,3,5,3,5,2,3,5,5,3,7,2,3,7,5,4,1,3,4,7,3}}
local sha={{45,26,7,7,35,36,0,3,37,4,4,38,2,4,38,5,4}}
local outer={
{"南牆",{{3,24,"Wall","Item_JadeBlock",1,1,0,0},{4,24,"Wall","Item_JadeBlock",1,1,0,0},{5,24,"Wall","Item_JadeBlock",1,1,0,0},{6,24,"Wall","Item_JadeBlock",1,1,0,0},{7,24,"Wall","Item_JadeBlock",1,1,0,0},{8,24,"Wall","Item_JadeBlock",1,1,0,0},{9,24,"Wall","Item_JadeBlock",1,1,0,0},{10,24,"Wall","Item_JadeBlock",1,1,0,0},{11,24,"Wall","Item_JadeBlock",1,1,0,0},{12,24,"Wall","Item_JadeBlock",1,1,0,0},{13,24,"Wall","Item_JadeBlock",1,1,0,0},{14,24,"Wall","Item_JadeBlock",1,1,0,0},{15,24,"Wall","Item_JadeBlock",1,1,0,0},{16,24,"Wall","Item_JadeBlock",1,1,0,0},{17,24,"Wall","Item_JadeBlock",1,1,0,0},{18,24,"Wall","Item_JadeBlock",1,1,0,0},{19,24,"Wall","Item_JadeBlock",1,1,0,0},{20,24,"Wall","Item_JadeBlock",1,1,0,0},{21,24,"Wall","Item_JadeBlock",1,1,0,0},{22,24,"Wall","Item_JadeBlock",1,1,0,0},{23,24,"Wall","Item_JadeBlock",1,1,0,0},{24,24,"Wall","Item_JadeBlock",1,1,0,0},{25,24,"Wall","Item_JadeBlock",1,1,0,0},{26,24,"Wall","Item_JadeBlock",1,1,0,0},{27,24,"Wall","Item_JadeBlock",1,1,0,0},{28,24,"Wall","Item_JadeBlock",1,1,0,0},{29,24,"Wall","Item_JadeBlock",1,1,0,0},{30,24,"Wall","Item_JadeBlock",1,1,0,0},{31,24,"Wall","Item_JadeBlock",1,1,0,0},{32,24,"Wall","Item_JadeBlock",1,1,0,0},{33,24,"Wall","Item_JadeBlock",1,1,0,0},{34,24,"Wall","Item_JadeBlock",1,1,0,0},{35,24,"Wall","Item_JadeBlock",1,1,0,0},{36,24,"Wall","Item_JadeBlock",1,1,0,0},{37,24,"Wall","Item_JadeBlock",1,1,0,0},{38,24,"Wall","Item_JadeBlock",1,1,0,0},{39,24,"Wall","Item_JadeBlock",1,1,0,0},{40,24,"Wall","Item_JadeBlock",1,1,0,0},{41,24,"Wall","Item_JadeBlock",1,1,0,0},{42,24,"Wall","Item_JadeBlock",1,1,0,0},{43,24,"Wall","Item_JadeBlock",1,1,0,0},{44,24,"Wall","Item_JadeBlock",1,1,0,0},{45,24,"Wall","Item_JadeBlock",1,1,0,0},{46,24,"Wall","Item_JadeBlock",1,1,0,0},{47,24,"Wall","Item_JadeBlock",1,1,0,0},{48,24,"Wall","Item_JadeBlock",1,1,0,0},{49,24,"Wall","Item_JadeBlock",1,1,0,0},{50,24,"Wall","Item_JadeBlock",1,1,0,0},{51,24,"Wall","Item_JadeBlock",1,1,0,0},{52,24,"Wall","Item_JadeBlock",1,1,0,0},{53,24,"Wall","Item_JadeBlock",1,1,0,0},{54,24,"Wall","Item_JadeBlock",1,1,0,0},{55,24,"Wall","Item_JadeBlock",1,1,0,0},{56,24,"Wall","Item_JadeBlock",1,1,0,0},{57,24,"Wall","Item_JadeBlock",1,1,0,0},{58,24,"Wall","Item_JadeBlock",1,1,0,0},{59,24,"Wall","Item_JadeBlock",1,1,0,0},{60,24,"Wall","Item_JadeBlock",1,1,0,0},{63,24,"Wall","Item_JadeBlock",1,1,0,0},{64,24,"Wall","Item_JadeBlock",1,1,0,0},{65,24,"Wall","Item_JadeBlock",1,1,0,0},{66,24,"Wall","Item_JadeBlock",1,1,0,0},{67,24,"Wall","Item_JadeBlock",1,1,0,0},{68,24,"Wall","Item_JadeBlock",1,1,0,0},{69,24,"Wall","Item_JadeBlock",1,1,0,0},{70,24,"Wall","Item_JadeBlock",1,1,0,0},{71,24,"Wall","Item_JadeBlock",1,1,0,0},{72,24,"Wall","Item_JadeBlock",1,1,0,0},{73,24,"Wall","Item_JadeBlock",1,1,0,0},{74,24,"Wall","Item_JadeBlock",1,1,0,0},{75,24,"Wall","Item_JadeBlock",1,1,0,0},{76,24,"Wall","Item_JadeBlock",1,1,0,0},{77,24,"Wall","Item_JadeBlock",1,1,0,0},{78,24,"Wall","Item_JadeBlock",1,1,0,0},{79,24,"Wall","Item_JadeBlock",1,1,0,0},{80,24,"Wall","Item_JadeBlock",1,1,0,0},{81,24,"Wall","Item_JadeBlock",1,1,0,0},{82,24,"Wall","Item_JadeBlock",1,1,0,0},{83,24,"Wall","Item_JadeBlock",1,1,0,0},{84,24,"Wall","Item_JadeBlock",1,1,0,0},{85,24,"Wall","Item_JadeBlock",1,1,0,0},{86,24,"Wall","Item_JadeBlock",1,1,0,0},{87,24,"Wall","Item_JadeBlock",1,1,0,0},{88,24,"Wall","Item_JadeBlock",1,1,0,0},{89,24,"Wall","Item_JadeBlock",1,1,0,0},{90,24,"Wall","Item_JadeBlock",1,1,0,0},{91,24,"Wall","Item_JadeBlock",1,1,0,0},{92,24,"Wall","Item_JadeBlock",1,1,0,0},{93,24,"Wall","Item_JadeBlock",1,1,0,0},{94,24,"Wall","Item_JadeBlock",1,1,0,0},{95,24,"Wall","Item_JadeBlock",1,1,0,0},{96,24,"Wall","Item_JadeBlock",1,1,0,0},{97,24,"Wall","Item_JadeBlock",1,1,0,0},{98,24,"Wall","Item_JadeBlock",1,1,0,0},{99,24,"Wall","Item_JadeBlock",1,1,0,0},{100,24,"Wall","Item_JadeBlock",1,1,0,0},{101,24,"Wall","Item_JadeBlock",1,1,0,0},{102,24,"Wall","Item_JadeBlock",1,1,0,0},{103,24,"Wall","Item_JadeBlock",1,1,0,0},{104,24,"Wall","Item_JadeBlock",1,1,0,0},{105,24,"Wall","Item_JadeBlock",1,1,0,0},{106,24,"Wall","Item_JadeBlock",1,1,0,0},{107,24,"Wall","Item_JadeBlock",1,1,0,0},{108,24,"Wall","Item_JadeBlock",1,1,0,0},{109,24,"Wall","Item_JadeBlock",1,1,0,0},{110,24,"Wall","Item_JadeBlock",1,1,0,0},{111,24,"Wall","Item_JadeBlock",1,1,0,0},{112,24,"Wall","Item_JadeBlock",1,1,0,0},{113,24,"Wall","Item_JadeBlock",1,1,0,0},{114,24,"Wall","Item_JadeBlock",1,1,0,0},{115,24,"Wall","Item_JadeBlock",1,1,0,0},{116,24,"Wall","Item_JadeBlock",1,1,0,0},{117,24,"Wall","Item_JadeBlock",1,1,0,0},{118,24,"Wall","Item_JadeBlock",1,1,0,0},{119,24,"Wall","Item_JadeBlock",1,1,0,0}}},
{"北牆",{{3,121,"Wall","Item_JadeBlock",1,1,0,0},{4,121,"Wall","Item_JadeBlock",1,1,0,0},{5,121,"Wall","Item_JadeBlock",1,1,0,0},{6,121,"Wall","Item_JadeBlock",1,1,0,0},{7,121,"Wall","Item_JadeBlock",1,1,0,0},{8,121,"Wall","Item_JadeBlock",1,1,0,0},{9,121,"Wall","Item_JadeBlock",1,1,0,0},{10,121,"Wall","Item_JadeBlock",1,1,0,0},{11,121,"Wall","Item_JadeBlock",1,1,0,0},{12,121,"Wall","Item_JadeBlock",1,1,0,0},{13,121,"Wall","Item_JadeBlock",1,1,0,0},{14,121,"Wall","Item_JadeBlock",1,1,0,0},{15,121,"Wall","Item_JadeBlock",1,1,0,0},{16,121,"Wall","Item_JadeBlock",1,1,0,0},{17,121,"Wall","Item_JadeBlock",1,1,0,0},{18,121,"Wall","Item_JadeBlock",1,1,0,0},{19,121,"Wall","Item_JadeBlock",1,1,0,0},{20,121,"Wall","Item_JadeBlock",1,1,0,0},{21,121,"Wall","Item_JadeBlock",1,1,0,0},{22,121,"Wall","Item_JadeBlock",1,1,0,0},{23,121,"Wall","Item_JadeBlock",1,1,0,0},{24,121,"Wall","Item_JadeBlock",1,1,0,0},{25,121,"Wall","Item_JadeBlock",1,1,0,0},{26,121,"Wall","Item_JadeBlock",1,1,0,0},{27,121,"Wall","Item_JadeBlock",1,1,0,0},{28,121,"Wall","Item_JadeBlock",1,1,0,0},{29,121,"Wall","Item_JadeBlock",1,1,0,0},{30,121,"Wall","Item_JadeBlock",1,1,0,0},{31,121,"Wall","Item_JadeBlock",1,1,0,0},{32,121,"Wall","Item_JadeBlock",1,1,0,0},{33,121,"Wall","Item_JadeBlock",1,1,0,0},{34,121,"Wall","Item_JadeBlock",1,1,0,0},{35,121,"Wall","Item_JadeBlock",1,1,0,0},{36,121,"Wall","Item_JadeBlock",1,1,0,0},{37,121,"Wall","Item_JadeBlock",1,1,0,0},{38,121,"Wall","Item_JadeBlock",1,1,0,0},{39,121,"Wall","Item_JadeBlock",1,1,0,0},{40,121,"Wall","Item_JadeBlock",1,1,0,0},{41,121,"Wall","Item_JadeBlock",1,1,0,0},{42,121,"Wall","Item_JadeBlock",1,1,0,0},{43,121,"Wall","Item_JadeBlock",1,1,0,0},{44,121,"Wall","Item_JadeBlock",1,1,0,0},{45,121,"Wall","Item_JadeBlock",1,1,0,0},{46,121,"Wall","Item_JadeBlock",1,1,0,0},{47,121,"Wall","Item_JadeBlock",1,1,0,0},{48,121,"Wall","Item_JadeBlock",1,1,0,0},{49,121,"Wall","Item_JadeBlock",1,1,0,0},{50,121,"Wall","Item_JadeBlock",1,1,0,0},{51,121,"Wall","Item_JadeBlock",1,1,0,0},{52,121,"Wall","Item_JadeBlock",1,1,0,0},{53,121,"Wall","Item_JadeBlock",1,1,0,0},{54,121,"Wall","Item_JadeBlock",1,1,0,0},{55,121,"Wall","Item_JadeBlock",1,1,0,0},{56,121,"Wall","Item_JadeBlock",1,1,0,0},{57,121,"Wall","Item_JadeBlock",1,1,0,0},{58,121,"Wall","Item_JadeBlock",1,1,0,0},{59,121,"Wall","Item_JadeBlock",1,1,0,0},{60,121,"Wall","Item_JadeBlock",1,1,0,0},{61,121,"Wall","Item_JadeBlock",1,1,0,0},{62,121,"Wall","Item_JadeBlock",1,1,0,0},{63,121,"Wall","Item_JadeBlock",1,1,0,0},{64,121,"Wall","Item_JadeBlock",1,1,0,0},{65,121,"Wall","Item_JadeBlock",1,1,0,0},{66,121,"Wall","Item_JadeBlock",1,1,0,0},{67,121,"Wall","Item_JadeBlock",1,1,0,0},{68,121,"Wall","Item_JadeBlock",1,1,0,0},{69,121,"Wall","Item_JadeBlock",1,1,0,0},{70,121,"Wall","Item_JadeBlock",1,1,0,0},{71,121,"Wall","Item_JadeBlock",1,1,0,0},{72,121,"Wall","Item_JadeBlock",1,1,0,0},{73,121,"Wall","Item_JadeBlock",1,1,0,0},{74,121,"Wall","Item_JadeBlock",1,1,0,0},{75,121,"Wall","Item_JadeBlock",1,1,0,0},{76,121,"Wall","Item_JadeBlock",1,1,0,0},{77,121,"Wall","Item_JadeBlock",1,1,0,0},{78,121,"Wall","Item_JadeBlock",1,1,0,0},{79,121,"Wall","Item_JadeBlock",1,1,0,0},{80,121,"Wall","Item_JadeBlock",1,1,0,0},{81,121,"Wall","Item_JadeBlock",1,1,0,0},{82,121,"Wall","Item_JadeBlock",1,1,0,0},{83,121,"Wall","Item_JadeBlock",1,1,0,0},{84,121,"Wall","Item_JadeBlock",1,1,0,0},{85,121,"Wall","Item_JadeBlock",1,1,0,0},{86,121,"Wall","Item_JadeBlock",1,1,0,0},{87,121,"Wall","Item_JadeBlock",1,1,0,0},{88,121,"Wall","Item_JadeBlock",1,1,0,0},{89,121,"Wall","Item_JadeBlock",1,1,0,0},{90,121,"Wall","Item_JadeBlock",1,1,0,0},{91,121,"Wall","Item_JadeBlock",1,1,0,0},{92,121,"Wall","Item_JadeBlock",1,1,0,0},{93,121,"Wall","Item_JadeBlock",1,1,0,0},{94,121,"Wall","Item_JadeBlock",1,1,0,0},{95,121,"Wall","Item_JadeBlock",1,1,0,0},{96,121,"Wall","Item_JadeBlock",1,1,0,0},{97,121,"Wall","Item_JadeBlock",1,1,0,0},{98,121,"Wall","Item_JadeBlock",1,1,0,0},{99,121,"Wall","Item_JadeBlock",1,1,0,0},{100,121,"Wall","Item_JadeBlock",1,1,0,0},{101,121,"Wall","Item_JadeBlock",1,1,0,0},{102,121,"Wall","Item_JadeBlock",1,1,0,0},{103,121,"Wall","Item_JadeBlock",1,1,0,0},{104,121,"Wall","Item_JadeBlock",1,1,0,0},{105,121,"Wall","Item_JadeBlock",1,1,0,0},{106,121,"Wall","Item_JadeBlock",1,1,0,0},{107,121,"Wall","Item_JadeBlock",1,1,0,0},{108,121,"Wall","Item_JadeBlock",1,1,0,0},{109,121,"Wall","Item_JadeBlock",1,1,0,0},{110,121,"Wall","Item_JadeBlock",1,1,0,0},{111,121,"Wall","Item_JadeBlock",1,1,0,0},{112,121,"Wall","Item_JadeBlock",1,1,0,0},{113,121,"Wall","Item_JadeBlock",1,1,0,0},{114,121,"Wall","Item_JadeBlock",1,1,0,0},{115,121,"Wall","Item_JadeBlock",1,1,0,0},{116,121,"Wall","Item_JadeBlock",1,1,0,0},{117,121,"Wall","Item_JadeBlock",1,1,0,0},{118,121,"Wall","Item_JadeBlock",1,1,0,0},{119,121,"Wall","Item_JadeBlock",1,1,0,0}}},
{"西牆",{{3,25,"Wall","Item_JadeBlock",1,1,0,0},{3,26,"Wall","Item_JadeBlock",1,1,0,0},{3,27,"Wall","Item_JadeBlock",1,1,0,0},{3,28,"Wall","Item_JadeBlock",1,1,0,0},{3,29,"Wall","Item_JadeBlock",1,1,0,0},{3,30,"Wall","Item_JadeBlock",1,1,0,0},{3,31,"Wall","Item_JadeBlock",1,1,0,0},{3,32,"Wall","Item_JadeBlock",1,1,0,0},{3,33,"Wall","Item_JadeBlock",1,1,0,0},{3,34,"Wall","Item_JadeBlock",1,1,0,0},{3,35,"Wall","Item_JadeBlock",1,1,0,0},{3,36,"Wall","Item_JadeBlock",1,1,0,0},{3,37,"Wall","Item_JadeBlock",1,1,0,0},{3,38,"Wall","Item_JadeBlock",1,1,0,0},{3,39,"Wall","Item_JadeBlock",1,1,0,0},{3,40,"Wall","Item_JadeBlock",1,1,0,0},{3,41,"Wall","Item_JadeBlock",1,1,0,0},{3,42,"Wall","Item_JadeBlock",1,1,0,0},{3,43,"Wall","Item_JadeBlock",1,1,0,0},{3,44,"Wall","Item_JadeBlock",1,1,0,0},{3,45,"Wall","Item_JadeBlock",1,1,0,0},{3,46,"Wall","Item_JadeBlock",1,1,0,0},{3,47,"Wall","Item_JadeBlock",1,1,0,0},{3,48,"Wall","Item_JadeBlock",1,1,0,0},{3,49,"Wall","Item_JadeBlock",1,1,0,0},{3,50,"Wall","Item_JadeBlock",1,1,0,0},{3,51,"Wall","Item_JadeBlock",1,1,0,0},{3,52,"Wall","Item_JadeBlock",1,1,0,0},{3,53,"Wall","Item_JadeBlock",1,1,0,0},{3,54,"Wall","Item_JadeBlock",1,1,0,0},{3,55,"Wall","Item_JadeBlock",1,1,0,0},{3,56,"Wall","Item_JadeBlock",1,1,0,0},{3,57,"Wall","Item_JadeBlock",1,1,0,0},{3,58,"Wall","Item_JadeBlock",1,1,0,0},{3,59,"Wall","Item_JadeBlock",1,1,0,0},{3,60,"Wall","Item_JadeBlock",1,1,0,0},{3,61,"Wall","Item_JadeBlock",1,1,0,0},{3,62,"Wall","Item_JadeBlock",1,1,0,0},{3,63,"Wall","Item_JadeBlock",1,1,0,0},{3,64,"Wall","Item_JadeBlock",1,1,0,0},{3,65,"Wall","Item_JadeBlock",1,1,0,0},{3,66,"Wall","Item_JadeBlock",1,1,0,0},{3,67,"Door","Item_JadeBlock",1,1,0,0},{3,68,"Wall","Item_JadeBlock",1,1,0,0},{3,69,"Wall","Item_JadeBlock",1,1,0,0},{3,70,"Wall","Item_JadeBlock",1,1,0,0},{3,71,"Wall","Item_JadeBlock",1,1,0,0},{3,72,"Wall","Item_JadeBlock",1,1,0,0},{3,73,"Wall","Item_JadeBlock",1,1,0,0},{3,74,"Wall","Item_JadeBlock",1,1,0,0},{3,75,"Wall","Item_JadeBlock",1,1,0,0},{3,76,"Wall","Item_JadeBlock",1,1,0,0},{3,77,"Wall","Item_JadeBlock",1,1,0,0},{3,78,"Wall","Item_JadeBlock",1,1,0,0},{3,79,"Wall","Item_JadeBlock",1,1,0,0},{3,80,"Wall","Item_JadeBlock",1,1,0,0},{3,81,"Wall","Item_JadeBlock",1,1,0,0},{3,82,"Wall","Item_JadeBlock",1,1,0,0},{3,83,"Wall","Item_JadeBlock",1,1,0,0},{3,84,"Wall","Item_JadeBlock",1,1,0,0},{3,85,"Wall","Item_JadeBlock",1,1,0,0},{3,86,"Wall","Item_JadeBlock",1,1,0,0},{3,87,"Wall","Item_JadeBlock",1,1,0,0},{3,88,"Wall","Item_JadeBlock",1,1,0,0},{3,89,"Wall","Item_JadeBlock",1,1,0,0},{3,90,"Wall","Item_JadeBlock",1,1,0,0},{3,91,"Wall","Item_JadeBlock",1,1,0,0},{3,92,"Wall","Item_JadeBlock",1,1,0,0},{3,93,"Wall","Item_JadeBlock",1,1,0,0},{3,94,"Wall","Item_JadeBlock",1,1,0,0},{3,95,"Wall","Item_JadeBlock",1,1,0,0},{3,96,"Wall","Item_JadeBlock",1,1,0,0},{3,97,"Wall","Item_JadeBlock",1,1,0,0},{3,98,"Wall","Item_JadeBlock",1,1,0,0},{3,99,"Wall","Item_JadeBlock",1,1,0,0},{3,100,"Wall","Item_JadeBlock",1,1,0,0},{3,101,"Wall","Item_JadeBlock",1,1,0,0},{3,102,"Wall","Item_JadeBlock",1,1,0,0},{3,103,"Wall","Item_JadeBlock",1,1,0,0},{3,104,"Wall","Item_JadeBlock",1,1,0,0},{3,105,"Wall","Item_JadeBlock",1,1,0,0},{3,106,"Wall","Item_JadeBlock",1,1,0,0},{3,107,"Wall","Item_JadeBlock",1,1,0,0},{3,108,"Wall","Item_JadeBlock",1,1,0,0},{3,109,"Wall","Item_JadeBlock",1,1,0,0},{3,110,"Wall","Item_JadeBlock",1,1,0,0},{3,111,"Wall","Item_JadeBlock",1,1,0,0},{3,112,"Wall","Item_JadeBlock",1,1,0,0},{3,113,"Wall","Item_JadeBlock",1,1,0,0},{3,114,"Wall","Item_JadeBlock",1,1,0,0},{3,115,"Wall","Item_JadeBlock",1,1,0,0},{3,116,"Wall","Item_JadeBlock",1,1,0,0},{3,117,"Wall","Item_JadeBlock",1,1,0,0},{3,118,"Wall","Item_JadeBlock",1,1,0,0},{3,119,"Wall","Item_JadeBlock",1,1,0,0},{3,120,"Wall","Item_JadeBlock",1,1,0,0}}},
{"東牆",{{119,25,"Wall","Item_JadeBlock",1,1,0,0},{119,26,"Wall","Item_JadeBlock",1,1,0,0},{119,27,"Wall","Item_JadeBlock",1,1,0,0},{119,28,"Wall","Item_JadeBlock",1,1,0,0},{119,29,"Wall","Item_JadeBlock",1,1,0,0},{119,30,"Wall","Item_JadeBlock",1,1,0,0},{119,31,"Wall","Item_JadeBlock",1,1,0,0},{119,32,"Wall","Item_JadeBlock",1,1,0,0},{119,33,"Wall","Item_JadeBlock",1,1,0,0},{119,34,"Wall","Item_JadeBlock",1,1,0,0},{119,35,"Wall","Item_JadeBlock",1,1,0,0},{119,36,"Wall","Item_JadeBlock",1,1,0,0},{119,37,"Wall","Item_JadeBlock",1,1,0,0},{119,38,"Wall","Item_JadeBlock",1,1,0,0},{119,39,"Wall","Item_JadeBlock",1,1,0,0},{119,40,"Wall","Item_JadeBlock",1,1,0,0},{119,41,"Wall","Item_JadeBlock",1,1,0,0},{119,42,"Wall","Item_JadeBlock",1,1,0,0},{119,43,"Wall","Item_JadeBlock",1,1,0,0},{119,44,"Wall","Item_JadeBlock",1,1,0,0},{119,45,"Wall","Item_JadeBlock",1,1,0,0},{119,46,"Wall","Item_JadeBlock",1,1,0,0},{119,47,"Wall","Item_JadeBlock",1,1,0,0},{119,48,"Wall","Item_JadeBlock",1,1,0,0},{119,49,"Wall","Item_JadeBlock",1,1,0,0},{119,50,"Wall","Item_JadeBlock",1,1,0,0},{119,51,"Wall","Item_JadeBlock",1,1,0,0},{119,52,"Wall","Item_JadeBlock",1,1,0,0},{119,53,"Wall","Item_JadeBlock",1,1,0,0},{119,54,"Wall","Item_JadeBlock",1,1,0,0},{119,55,"Wall","Item_JadeBlock",1,1,0,0},{119,56,"Wall","Item_JadeBlock",1,1,0,0},{119,57,"Wall","Item_JadeBlock",1,1,0,0},{119,58,"Wall","Item_JadeBlock",1,1,0,0},{119,59,"Wall","Item_JadeBlock",1,1,0,0},{119,60,"Wall","Item_JadeBlock",1,1,0,0},{119,61,"Wall","Item_JadeBlock",1,1,0,0},{119,62,"Wall","Item_JadeBlock",1,1,0,0},{119,63,"Wall","Item_JadeBlock",1,1,0,0},{119,64,"Wall","Item_JadeBlock",1,1,0,0},{119,65,"Wall","Item_JadeBlock",1,1,0,0},{119,66,"Wall","Item_JadeBlock",1,1,0,0},{119,67,"Door","Item_JadeBlock",1,1,0,0},{119,68,"Wall","Item_JadeBlock",1,1,0,0},{119,69,"Wall","Item_JadeBlock",1,1,0,0},{119,70,"Wall","Item_JadeBlock",1,1,0,0},{119,71,"Wall","Item_JadeBlock",1,1,0,0},{119,72,"Wall","Item_JadeBlock",1,1,0,0},{119,73,"Wall","Item_JadeBlock",1,1,0,0},{119,74,"Wall","Item_JadeBlock",1,1,0,0},{119,75,"Wall","Item_JadeBlock",1,1,0,0},{119,76,"Wall","Item_JadeBlock",1,1,0,0},{119,77,"Wall","Item_JadeBlock",1,1,0,0},{119,78,"Wall","Item_JadeBlock",1,1,0,0},{119,79,"Wall","Item_JadeBlock",1,1,0,0},{119,80,"Wall","Item_JadeBlock",1,1,0,0},{119,81,"Wall","Item_JadeBlock",1,1,0,0},{119,82,"Wall","Item_JadeBlock",1,1,0,0},{119,83,"Wall","Item_JadeBlock",1,1,0,0},{119,84,"Wall","Item_JadeBlock",1,1,0,0},{119,85,"Wall","Item_JadeBlock",1,1,0,0},{119,86,"Wall","Item_JadeBlock",1,1,0,0},{119,87,"Wall","Item_JadeBlock",1,1,0,0},{119,88,"Wall","Item_JadeBlock",1,1,0,0},{119,89,"Wall","Item_JadeBlock",1,1,0,0},{119,90,"Wall","Item_JadeBlock",1,1,0,0},{119,91,"Wall","Item_JadeBlock",1,1,0,0},{119,92,"Wall","Item_JadeBlock",1,1,0,0},{119,93,"Wall","Item_JadeBlock",1,1,0,0},{119,94,"Wall","Item_JadeBlock",1,1,0,0},{119,95,"Wall","Item_JadeBlock",1,1,0,0},{119,96,"Wall","Item_JadeBlock",1,1,0,0},{119,97,"Wall","Item_JadeBlock",1,1,0,0},{119,98,"Wall","Item_JadeBlock",1,1,0,0},{119,99,"Wall","Item_JadeBlock",1,1,0,0},{119,100,"Wall","Item_JadeBlock",1,1,0,0},{119,101,"Wall","Item_JadeBlock",1,1,0,0},{119,102,"Wall","Item_JadeBlock",1,1,0,0},{119,103,"Wall","Item_JadeBlock",1,1,0,0},{119,104,"Wall","Item_JadeBlock",1,1,0,0},{119,105,"Wall","Item_JadeBlock",1,1,0,0},{119,106,"Wall","Item_JadeBlock",1,1,0,0},{119,107,"Wall","Item_JadeBlock",1,1,0,0},{119,108,"Wall","Item_JadeBlock",1,1,0,0},{119,109,"Wall","Item_JadeBlock",1,1,0,0},{119,110,"Wall","Item_JadeBlock",1,1,0,0},{119,111,"Wall","Item_JadeBlock",1,1,0,0},{119,112,"Wall","Item_JadeBlock",1,1,0,0},{119,113,"Wall","Item_JadeBlock",1,1,0,0},{119,114,"Wall","Item_JadeBlock",1,1,0,0},{119,115,"Wall","Item_JadeBlock",1,1,0,0},{119,116,"Wall","Item_JadeBlock",1,1,0,0},{119,117,"Wall","Item_JadeBlock",1,1,0,0},{119,118,"Wall","Item_JadeBlock",1,1,0,0},{119,119,"Wall","Item_JadeBlock",1,1,0,0},{119,120,"Wall","Item_JadeBlock",1,1,0,0}}},
{"山門",{{61,22,"Build_TheBigGate","Item_JadeBlock",10,8,4,6}}},
{"儀仗",{{56,17,"Building_StoneLion","Item_JadeBlock",1,1,0,0},{56,27,"Building_StoneLion","Item_JadeBlock",1,1,0,0},{56,4,"StreetLight","Item_JadeBlock",1,1,0,0},{56,9,"StreetLight","Item_JadeBlock",1,1,0,0},{56,14,"StreetLight","Item_JadeBlock",1,1,0,0},{56,22,"StreetLight","Item_JadeBlock",1,1,0,0},{67,17,"Building_StoneLion","Item_JadeBlock",1,1,0,0},{67,27,"Building_StoneLion","Item_JadeBlock",1,1,0,0},{67,4,"StreetLight","Item_JadeBlock",1,1,0,0},{67,9,"StreetLight","Item_JadeBlock",1,1,0,0},{67,14,"StreetLight","Item_JadeBlock",1,1,0,0},{67,22,"StreetLight","Item_JadeBlock",1,1,0,0},{7,46,"StreetLight","Item_JadeBlock",1,1,0,0},{7,66,"StreetLight","Item_JadeBlock",1,1,0,0},{7,82,"StreetLight","Item_JadeBlock",1,1,0,0},{7,95,"StreetLight","Item_JadeBlock",1,1,0,0},{115,46,"StreetLight","Item_JadeBlock",1,1,0,0},{115,66,"StreetLight","Item_JadeBlock",1,1,0,0},{115,82,"StreetLight","Item_JadeBlock",1,1,0,0},{115,95,"StreetLight","Item_JadeBlock",1,1,0,0}}},
{"琴棋庭",{{88,47,"StreetLight","Item_JadeBlock",1,1,0,0},{88,53,"StreetLight","Item_JadeBlock",1,1,0,0},{89,48,"GoTable","Item_DarksteelBlock",3,1,1,0},{89,51,"GuzhengTable","Item_DarksteelBlock",3,1,1,0},{98,47,"StreetLight","Item_JadeBlock",1,1,0,0},{98,53,"StreetLight","Item_JadeBlock",1,1,0,0},{97,48,"GoTable","Item_DarksteelBlock",3,1,1,0},{97,51,"GuzhengTable","Item_DarksteelBlock",3,1,1,0},{87,50,"CageShelf","Item_DarksteelBlock",2,2,1,1},{99,50,"CageShelf","Item_DarksteelBlock",2,2,1,1}}},
{"護山劍陣",{{62,27,"Building_BigSwordPillar","Item_DarksteelBlock",4,3,2,1}}},
}

local candidate="五行八卦"
local function num(x) local v=x+0 assert(type(v)=="number" and v==math.floor(v)) return v end
local function home(m)
 local f=GameMain:GetMod("TWJ_Founders",true)
 local a=m.Things:GetPlayerActiveNpcs()
 for i=0,num(a.Count)-1 do if f:Identifies(a[i],76018202) then return true end end
 return false
end
local function key(c,x,y)
 if x<1 or y<1 or x>=c.n-1 or y>=c.n-1 then return nil end
 local k=num(c.g:P2Key(x,y))
 assert(c.g:KeyVaild(k))
 local p=c.g:Key2P(k)
 assert(num(p[0])==x and num(p[1])==y)
 return k
end
local function at(c,k,ty) return c.map.Things:GetThingAtGrid(k,ty) end
local function virtual(c,k)
 local a=c.map.Things:GetVirtualBuildings(k)
 return a and num(a.Count)>0
end
local function inside(j,x,y,r)
 return x>=j.x-r and x<=j.u+r and y>=j.y-r and y<=j.v+r
end
local function job(label,group)
 return {label=label,group=group,cells={},seen={},parts={},x=99999,y=99999,u=-1,v=-1}
end
local function cell(c,j,x,y,pool,leaveGrass)
 local k=assert(key(c,x,y))
 if not j.seen[k] then
  j.seen[k]=true
  j.cells[#j.cells+1]={k=k,x=x,y=y,pool=pool,leave=leaveGrass}
  j.x=math.min(j.x,x) j.y=math.min(j.y,y) j.u=math.max(j.u,x) j.v=math.max(j.v,y)
 end
 return k
end
local function reserve(c,j)
 for _,a in ipairs(j.cells) do c.res[a.k]=true end
end
local function layouts(c)
 local o=c.o
 local D=X.g_emThingDir
 local dirs={D.Up,D.Right,D.Down,D.Left}
 local function room(r,i)
  local x,y,w,h,wall,door,dx,dy=(table.unpack or unpack)(r,1,8)
  x=x+o y=y+o
  local j=job(i==30 and "太和正殿" or "院"..i,"rooms")
  j.hall=i==30
  local function add(t,u,v)
   local a=defs[t]
   j.parts[#j.parts+1]={cell(c,j,x+u,y+v),a[1],a[2],dirs[a[3]]}
  end
  local d=defs[door][3]
  cell(c,j,x+dx+(d==2 and 1 or d==4 and -1 or 0),y+dy+(d==1 and 1 or d==3 and -1 or 0))
  for u=0,w-1 do for v=0,h-1 do
   cell(c,j,x+u,y+v,i==37 and math.abs(u-6)<=1 and math.abs(v-6)<=1)
   if u==dx and v==dy then add(door,u,v)
   elseif u==0 or v==0 or u==w-1 or v==h-1 then add(wall,u,v) end
  end end
  for n=9,#r,3 do add(r[n],r[n+1],r[n+2]) end
  reserve(c,j)
  if i~=50 and (c.scope=="all" or c.scope=="rooms" or c.scope=="grounds" or (c.scope=="hall" and i==30) or (c.scope=="trial" and i==15)) then
   c.fixed[#c.fixed+1]=j
  end
 end
 for i,r in ipairs(rooms) do room(r,i>42 and i+1 or i) end
 room(sha[1],50)
 for _,group in ipairs(outer) do
  local j=job(group[1],"outer")
  for _,r in ipairs(group[2]) do
   local x,y,name,stuff,w,h,dx,dy=(table.unpack or unpack)(r)
   x=x+o y=y+o
   for a=x-dx,x-dx+w-1 do for b=y-dy,y-dy+h-1 do cell(c,j,a,b) end end
   j.parts[#j.parts+1]={assert(key(c,x,y)),name,stuff,D.Down}
   if name=="Build_TheBigGate" or name=="Building_BigSwordPillar" then j.unique=name end
  end
  reserve(c,j)
  if c.scope=="all" or c.scope=="grounds" or c.scope=="outer" then c.fixed[#c.fixed+1]=j end
 end
 for x=58,65 do for y=32,40 do c.res[key(c,o+x,o+y)]=true end end
end
local function danger(c)
 c.threats={}
 local l=assert(c.map.Things.m_lisNpcs)
 for i=0,num(l.Count)-1 do
  local a=l[i]
  if a and a.IsValid then
   assert(type(a.IsEnemyThing)=="boolean" and type(a.IsBoss)=="boolean" and type(a.IsEliteEnemy)=="boolean")
  end
  if a and a.IsValid and (a.IsEnemyThing or a.IsBoss or a.IsEliteEnemy) then
   local k=num(a.Key)
   if c.g:KeyVaild(k) then
    local p=c.g:Key2P(k)
    c.threats[#c.threats+1]={num(p[0]),num(p[1])}
   end
  end
 end
end
local function unsafe(c,j)
 for _,p in ipairs(c.threats) do if inside(j,p[1],p[2],8) then return true end end
end
local function locked(a)
 return a.LockSelf or (a.Lock and a.Lock.IsLocked) or (a.CMDLock and a.CMDLock.IsLocked)
end
local trees={TreePoplar=true,TreePine=true}
-- The game implements mountains and ore veins as PlantThing. Never remove by type alone.
local plainRock={RockBrown=true,RockGray=true,LittleRock=true}
local mineral={RockMarble=true,RockJade=true,RockCinnabar=true,IronOre=true,CopperOre=true,
 SilverOre=true,RockLing=true,Darksteel=true,LingStone=true}
local ground={Soil=true,Soil_Sand=true,StoneLand=true,FertileSoil=true,SandLand=true,Sand=true,StoneSnow=true}
-- LittleRock overrides the Kind inherited from RockBase in Plant_Wild.xml.
local function matches(a,key)
 local kinds=X.g_emPlantKind
 return kinds and kinds[key]~=nil and a.def.Plant and a.def.Plant.Kind==kinds[key]
end
local function rockKind(a)
 local n=a.def.Name
 return plainRock[n] and matches(a,n=="LittleRock" and "LowPlant" or "Mine")
end
local wild={Dandelion=true,Flower1=true,Flower2=true,Flower3=true,Flower4=true,Flower5=true,
 ShiChe=true,Raspberry=true}
-- Exact definition names only. Giant/dead ginkgo and other crops never match.
local garden={Healroot="LowPlant",TreeGinkgo="HighPlant"}
local function gardenArea(k)
 local mgr=assert(X.AreaMgr.Instance)
 return mgr:CheckArea(k,"Plant") or mgr:CheckArea(k,"DisciplePlant")
     or mgr:CheckArea(k,"LingPlant") or mgr:CheckArea(k,"Room")
end
local function gardenBlock(k)
 local ok,area=pcall(gardenArea,k)
 if not ok then return "種植區未核實" end
 if area then return "種植區或房間" end
end
local function rockCheck(c,h,a,t)
 if t.IsWater or num(t.IsFloor)~=0 or not ground[t.Name] or h.pool then return "保護地表" end
 if not rockKind(a) then return "岩種未核實" end
 if a.AtRoom or a.IsPlayerThing~=false or num(a.Count)~=1 then return "房間或受保護岩石" end
 if a.def.Name~="LittleRock" then
  for x=h.x-1,h.x+1 do for y=h.y-1,h.y+1 do
   local k=key(c,x,y)
   if not k or virtual(c,k) or at(c,k,c.T.Building) then return "鄰接建築" end
  end end
 end
end
local function classify(a,T,allowRock,transplant)
 if not a.IsValid or locked(a) then return nil,"使用中" end
 if a.ThingType==T.Item then
  if a.def.Name=="Item_TWJ_Coffer" then return nil,"寶庫" end
  if a.IsFaBao or a.IsMiBao or a.IsGodFabao or a.IsFabaoEmbryo or num(a.EquipByWho)>0 or
     num(a.InWhoseBag)>0 or num(a.InWhoseHand)>0 or num(a.IsLockInBag)>0 or
     num(a.Count)<=0 or num(a.FreeCount)~=num(a.Count) then return nil,"保護物品" end
  return "item"
 end
 if a.ThingType==T.Plant then
  if a.bLingPlant or a.InYunYang or a.areaLingPlant or a.GlowPlant or a.IsPlayerThing then return nil,"保護植物" end
  local n=a.def.Name
  if n=="Grass" or n=="LongGrass" then return "grass" end
  if trees[n] then return "tree" end
  -- Only full ④/⑧ checks may propose moving additional named plants.
  if transplant and garden[n] then
   if a.IsPlayerThing~=false or a.AtRoom or num(a.Count)~=1 or not matches(a,garden[n]) then
    return nil,"移植未核實"
   end
   local why=gardenBlock(num(a.Key))
   if why then return nil,why end
   return "tree"
  end
  if transplant and (wild[n] or n=="TreePear") and not a.AtRoom and a.IsPlayerThing==false
   and num(a.Count)==1 and matches(a,n=="TreePear" and "HighPlant" or "LowPlant") then
   return "tree"
  end
  if plainRock[n] then
   if allowRock then return "rock" end
   return nil,"普通山岩"
  end
  if mineral[n] then return nil,"保護礦脈" end
  return nil,"其他植物或礦石"
 end
 if a.ThingType==T.Npc then return nil,"人物動物" end
 return nil,"建築或其他物件"
end
local function free(c,k,x,y,kind,care)
 if not k or c.res[k] or c.taken[k] or c.proposed[k] then return false end
 for _,p in ipairs(c.threats) do if math.abs(x-p[1])<=8 and math.abs(y-p[2])<=8 then return false end end
 local t=c.map.Terrain:GetTerrain(k)
 if not t or t.IsWater~=false or num(t.IsFloor)~=0 or not c.map:CheckGridWalkAble(k,c.strict) or virtual(c,k) then return false end
 if kind=="tree" and (not (t.Fertility+0>0) or (c.transplant and not ground[t.Name])) then return false end
 local a=c.map.Things:GetThingsAtGrid(k)
 if a and num(a.Count)>0 then return false end
 for _,ty in ipairs(c.types) do if at(c,k,ty) then return false end end
 if care then
  local fertility=t.Fertility+0
  if not (fertility>=0.6 and fertility<=2) or gardenBlock(k) then return false end
 end
 return true
end
local function destination(c,j,kind,name)
 local care=garden[name]
 local cursor=care and "garden" or kind
 local list=c.spots
 if not list then
  list={} c.spots=list
  local function point(x,y)
   if x>=2 and y>=2 and x<c.n-2 and y<c.n-2 then list[#list+1]={x,y} end
  end
  for r=1,10 do
   for x=j.x-r,j.u+r do point(x,j.y-r) point(x,j.v+r) end
   for y=j.y-r+1,j.v+r-1 do point(j.x-r,y) point(j.u+r,y) end
  end
 end
 for n=c.next[cursor] or 1,#list do
  local x,y=list[n][1],list[n][2]
  local k=key(c,x,y)
  if free(c,k,x,y,kind,care) then c.next[cursor]=n+1 c.proposed[k]=true return {k,x,y} end
 end
end
local function existing(c,name)
 local l=c.map.Things:FindBuildingForName(name)
 if l and num(l.Count)>0 then return assert(l[0]) end
end
local function sample(h,a)
 local n=a.def.Name
 if type(n)~="string" or #n>32 or not n:match("^[%w_]+$") then n="?" end
 return {name=n,where=n.."("..h.x..","..h.y..")"}
end
local function check(c,j)
 j.obstacle=nil
 local T=c.T
 if c.grassOnly then
  if unsafe(c,j) then return nil,"敵對附近" end
  local p={grass={},rock={},item={},tree={}}
  for _,h in ipairs(j.cells) do
   local k=h.k
   local a=at(c,k,T.Plant)
   if a and classify(a,T,false)=="grass" and num(a.Key)==k and not h.pool then
    local t=c.map.Terrain:GetTerrain(k)
    local l=c.map.Things:GetThingsAtGrid(k)
    if t and t.IsWater==false and num(t.IsFloor)==0 and not virtual(c,k)
     and not at(c,k,T.Item) and not at(c,k,T.Npc) and not at(c,k,T.Building)
     and l and num(l.Count)==1 and num(l[0].ID)==num(a.ID) and c.map:CheckGridWalkAble(k,c.strict) then
     p.grass[#p.grass+1]={a=a,id=num(a.ID),k=k,n=num(a.Count),kind="grass",name=a.def.Name}
    end
   end
  end
  if #p.grass==0 then return nil,"無需清理" end
  return p
 end
 if j.unique and existing(c,j.unique) then return nil,"已有" end
 local same=0
 for _,a in ipairs(j.parts) do
  local prev=at(c,a[1],T.Building)
  if prev and prev.def.Name==a[2] and num(prev.Key)==a[1] and prev.BuildingState==X.g_emBuildingState.Working then same=same+1 end
  if not c.mgr:GetDef(T.Building,a[2],false) or (a[3] and not c.mgr:GetDef(T.Item,a[3],false)) then return nil,"缺定義" end
 end
 if same==#j.parts then return nil,"已有" end
 if same>0 then return nil,"部分已建" end
 if unsafe(c,j) then return nil,"敵對附近" end
 local plan={grass={},rock={},tree={},item={}}
 local allowRock=c.rock and j.group~="wonders"
 local function add(a,h,t)
  local kind,why=classify(a,T,allowRock,c.transplant)
  if kind=="tree" and not trees[a.def.Name] and
   (t.IsWater or num(t.IsFloor)~=0 or not ground[t.Name] or h.pool) then return "保護地表" end
  if not kind then return why end
  if kind=="rock" then
   local why=rockCheck(c,h,a,t)
   if why then return why end
  end
  if h.leave and kind=="grass" then return end
  if num(a.Key)~=h.k then return "跨格物件" end
  plan[kind][#plan[kind]+1]={a=a,id=num(a.ID),k=h.k,n=num(a.Count),kind=kind,name=a.def.Name}
 end
 for _,h in ipairs(j.cells) do
  local k=h.k
  local t=c.map.Terrain:GetTerrain(k)
  if not t or type(t.IsWater)~="boolean" then return nil,"地形未知" end
  if t.IsWater and not (h.pool and (t.Name=="ShallowWater" or t.Name=="LingWater")) then return nil,"水域" end
  if (h.pool or j.unique and j.group=="wonders") and num(t.IsFloor)~=0 then return nil,"地板" end
  if virtual(c,k) or at(c,k,T.Building) then return nil,"建築藍圖" end
  if at(c,k,T.Npc) then return nil,"人物動物" end
  local found={}
  local before=#plan.rock
  local l=c.map.Things:GetThingsAtGrid(k)
  if l then for i=0,num(l.Count)-1 do
   local a=assert(l[i])
   if found[num(a.ID)] then return nil,"格資料重複" end
   local why=add(a,h,t)
   if why then
    if a.ThingType==T.Plant then j.obstacle=sample(h,a) end
    return nil,why
   end
   found[num(a.ID)]=true
  end end
  for _,ty in ipairs(c.movable) do
   local a=at(c,k,ty)
   if a and not found[num(a.ID)] then return nil,"格資料不符" end
  end
  if #plan.rock>before then
   if num(l.Count)~=1 or not at(c,k,T.Plant) then return nil,"岩格混用" end
  elseif not t.IsWater and not c.map:CheckGridWalkAble(k,c.strict) then return nil,"山地或不通" end
 end
 if c.clear then
  -- Dry clearance leaves trees and items in place. These are never moved by this path.
  plan.tree={} plan.item={}
  if #plan.rock+#plan.grass==0 then return nil,"無需清理" end
  return plan
 end
 c.proposed={} c.spots=nil c.next={}
 for _,kind in ipairs({"tree","item"}) do for _,r in ipairs(plan[kind]) do
  r.dest=destination(c,j,kind,r.name)
  if not r.dest then
   if kind=="tree" then
    local xy=c.g:Key2P(r.k)
    j.obstacle=sample({x=num(xy[0]),y=num(xy[1])},r.a)
   end
   return nil,"無安全落點"
  end
 end end
 return plan
end
local function inc(c,why)
 c.reasons[why]=(c.reasons[why] or 0)+1
end
local function saveplan(c,j,p,why)
 local ob=j.obstacle
 if ob and not p and why~="使用中" then
  local prev=c.examples[ob.name]
  c.examples[ob.name]={hits=(prev and prev.hits or 0)+1,where=prev and prev.where or ob.where}
 end
 if j.hall and (c.rock or c.grassOnly) then
  c.hall=p and ("草"..#p.grass.." 岩"..#p.rock..(c.transplant and " 移植"..#p.tree or "")) or (why..(ob and " "..ob.where or ""))
 end
 if p then
  if c.rock then
   j.understood={}
   for _,r in ipairs(p.rock) do j.understood[r.k]={r.id,r.name} end
  end
  for _,r in ipairs(p.tree) do
   if garden[r.name] then c.plants[r.name]=c.plants[r.name]+1 end
  end
  c.ready=c.ready+1
  c.by[j.group]=c.by[j.group]+1
  for _,kind in ipairs({"tree","item","grass","rock"}) do
   c.est[kind]=c.est[kind]+#p[kind]
   for _,a in ipairs(p[kind]) do if a.dest then c.taken[a.dest[1]]=true end end
  end
  c.work[#c.work+1]=j
 elseif why=="無需清理" then c.empty=c.empty+1
 elseif why=="已有" then c.had=c.had+1
 elseif why=="人物動物" or why=="使用中" then c.wait=c.wait+1 c.work[#c.work+1]=j
 else inc(c,why) end
end
local function mark(c,x,y)
 for a=x-10,x+10 do for b=y-10,y+10 do
  local k=key(c,a,b)
  if k then c.res[k]=true end
 end end
end
local function seek(c,w)
 local name,title,x,y=w[1],w[2],w[3],w[4]
 local prev=existing(c,name)
 if prev then c.had=c.had+1 return end
 if not c.mgr:GetDef(c.T.Building,name,false) then inc(c,"缺定義") return end
 local pool={}
 local function add(a,b)
  if a>=12 and b>=12 and a<=c.n-13 and b<=c.n-13 then
   pool[#pool+1]={a,b,(a-x)^2+(b-y)^2}
  end
 end
 add(x,y)
 -- Additional sites outside the central plan only. Sort ties deterministically.
 for i=12,c.n-13,6 do
  for _,a in ipairs({12,c.n-13,18,c.n-19}) do add(i,a) add(a,i) end
 end
 table.sort(pool,function(a,b)
  if a[3]~=b[3] then return a[3]<b[3] end
  if a[1]~=b[1] then return a[1]<b[1] end
  return a[2]<b[2]
 end)
 local seen,first,found,ob={},nil,nil,nil
 for i,pos in ipairs(pool) do
  if i%4==0 then coroutine.yield() end
  local a,b=pos[1],pos[2]
  local k=key(c,a,b)
  if not seen[k] then
   seen[k]=true
   local j=job(title,"wonders")
   j.unique=name j.parts={{k,name,nil,X.g_emThingDir.Down}}
   local why
   if pos[3]>0 and a+10>=c.o+1 and a-10<=c.o+121 and b+10>=c.o+1 and b-10<=c.o+121 then why="預留區" end
   if not why then
    for u=a-10,a+10 do
     for v=b-10,b+10 do
      local core=u>=a-1 and u<=a+(name=="Building_OuterWorld" and 1 or 2) and math.abs(v-b)<=1
      local q=cell(c,j,u,v,false,not core)
      if c.res[q] or c.taken[q] then why="預留區" break end
     end
     if why then break end
    end
   end
   if not why then
    local p
    p,why=check(c,j)
    if p then
     reserve(c,j) saveplan(c,j,p)
     c.coords[#c.coords+1]=title.."("..a..","..b..")"
     if pos[3]>0 then c.shift=c.shift+1 end
     return
    end
    if why=="人物動物" or why=="使用中" then found=found or j end
   end
   if not first then first=why ob=j.obstacle end
  end
 end
 if found then reserve(c,found) saveplan(c,found,nil,"人物動物")
 else saveplan(c,{obstacle=ob},nil,first or "無合適選址") end
end
local function scan(c)
 layouts(c)
 danger(c)
 local sites={{"LingShu","樹",15+c.o,106+c.o},{"Building_DiMu","碑",12,12},{"Building_OuterWorld","裂",c.n-13,12}}
 for _,w in ipairs(sites) do
  local b=existing(c,w[1])
  if b then
   local p=c.g:Key2P(num(b.Key))
   mark(c,num(p[0]),num(p[1]))
  end
 end
 if c.scope=="all" or c.scope=="wonders" then
  for _,w in ipairs(sites) do c.now="選址 "..w[2] seek(c,w) coroutine.yield() end
 end
 for i,j in ipairs(c.fixed) do
  c.now="預檢 "..i.."/"..#c.fixed
  if i%3==0 then coroutine.yield() end
  saveplan(c,j,check(c,j))
 end
 c.taken={}
end
local function move(c,r)
 local a=r.a
 assert(num(a.ID)==r.id and num(a.Count)==r.n and num(a.Key)==r.k and a.def.Name==r.name and classify(a,c.T,c.rock,c.transplant)==r.kind)
 if r.dest then
  local k,x,y=r.dest[1],r.dest[2],r.dest[3]
  c.proposed[k]=nil
  assert(free(c,k,x,y,r.kind,garden[r.name]))
  if garden[r.name] then
   local t=assert(c.map.Terrain:GetTerrain(r.k))
   assert(t.IsWater==false and num(t.IsFloor)==0 and ground[t.Name] and not virtual(c,r.k)
    and not at(c,r.k,c.T.Npc) and not at(c,r.k,c.T.Building))
  end
  a:SetPostion(k,false,true,false,true)
  local b=assert(at(c,k,a.ThingType))
  assert(a.IsValid and num(a.Key)==k and num(b.ID)==r.id and num(b.Count)==r.n)
 else
  assert(r.kind=="grass" or (r.kind=="rock" and c.rock and plainRock[r.name]))
  assert(not at(c,r.k,c.T.Npc) and not at(c,r.k,c.T.Building) and not virtual(c,r.k))
  local present=assert(at(c,r.k,c.T.Plant))
  assert(num(present.ID)==r.id)
  if r.kind=="rock" then
   local xy=c.g:Key2P(r.k)
   assert(not rockCheck(c,{x=num(xy[0]),y=num(xy[1])},a,c.map.Terrain:GetTerrain(r.k)))
  end
  c.mgr:RemoveThing(a,false,false)
 end
 local old=c.map.Things:GetThingsAtGrid(r.k)
 if old then for i=0,num(old.Count)-1 do assert(num(old[i].ID)~=r.id) end end
 c.used[r.kind]=c.used[r.kind]+1
end
-- Rock removal gets a separate tick. Re-read occupants and navigation before building.
local function quarry(c,j,p)
 assert(c.rock and j.group~="wonders")
 if not j.understood then j.understood={} end
 for _,r in ipairs(p.rock) do
  local pair=j.understood[r.k]
  if not pair or pair[1]~=r.id or pair[2]~=r.name then return false end
 end
 j.dug=j.dug or {}
 for i=1,math.min(12,#p.rock) do
  local r=p.rock[i]
  move(c,r)
  j.understood[r.k]=nil
  j.dug[#j.dug+1]=r.k
 end
 return true
end
local function perform(c,j,p)
 assert(#p.rock==0)
 for _,kind in ipairs({"tree","item","grass"}) do
  for _,r in ipairs(p[kind]) do move(c,r) end
 end
 if c.clear then c.done=c.done+1 return end
 local after=assert(check(c,j))
 assert(#after.tree+#after.item+#after.grass+#after.rock==0)
 for _,a in ipairs(j.parts) do
  assert(not at(c,a[1],c.T.Building) and not at(c,a[1],c.T.Npc) and not virtual(c,a[1]))
  local b=assert(c.mgr:AddBuildingThing(a[1],a[2],c.map,a[3],a[4]))
  if b.BuildingState~=X.g_emBuildingState.Working then b:BuildFinish(true,false) end
  assert(num(b.Key)==a[1] and b.def.Name==a[2] and b.BuildingState==X.g_emBuildingState.Working)
  c.pieces=c.pieces+1
 end
 c.done=c.done+1
end
local function summary(c)
 local out={c.seed.." · "..c.n.."格",c.now}
 if c.scanned then
  out[#out+1]=(c.clear and "預檢可清 " or "預檢可建 ")..c.by.rooms.."院 "..c.by.wonders.."奇觀 "..c.by.outer.."組，已有"..c.had.." 待查"..c.wait
  out[#out+1]="預計清草"..c.est.grass..(c.transplant and " 移植" or " 移樹")..c.est.tree.." 搬物"..c.est.item..(c.rock and " 清岩"..c.est.rock or "")
  if c.transplant then
   out[#out]=out[#out].."（含藥草"..c.plants.Healroot.." 銀杏"..c.plants.TreeGinkgo.."）"
  end
  if c.hall then out[#out+1]="正殿預檢 "..c.hall end
  if #c.coords>0 then out[#out+1]="改址"..c.shift.." "..table.concat(c.coords," ") end
 end
 if c.build then
  out[#out+1]="完成"..c.done.."區 "..(c.clear and "未建造" or (c.pieces.."件")).."，清草"..c.used.grass..(c.rock and " 清岩"..c.used.rock or "")..(c.clear and "" or (c.transplant and " 移植" or " 移樹")..c.used.tree.." 搬物"..c.used.item)
 end
 local reasons={}
 for k,v in pairs(c.reasons) do reasons[#reasons+1]=k..v end
 table.sort(reasons)
 if #reasons>0 then out[#out+1]="略過首因 "..table.concat(reasons," ") end
 if c.scanned and not c.build then
  local rank={}
  for _,e in pairs(c.examples) do rank[#rank+1]=e end
  table.sort(rank,function(a,b)
   if a.hits~=b.hits then return a.hits>b.hits end
   return a.where<b.where
  end)
  if #rank>0 then
   local hits={}
   for i=1,math.min(2,#rank) do hits[i]=rank[i].where.."×"..rank[i].hits end
   out[#out+1]="受阻例 "..table.concat(hits," ")
  end
 end
 return table.concat(out,"\n")
end
local function finish(msg)
 local c=M.active
 c.now=msg
 M.last=summary(c)
 M.active=nil
 return M.last
end
local function start(mode,scope)
 local rock=mode=="survey23" or mode=="clear23" or mode=="build23"
 local clear=mode=="grass23" or mode=="clear23" or (mode=="survey23" and scope~="all")
 if rock then
  assert((scope=="all" and not clear) or ((scope=="grounds" or scope=="hall") and clear))
 end
 local map=X.World.Instance.map
 local g=X.GridMgr.Inst
 local n=num(g.Size)
 if n<123 or n*n~=num(g.GridCount) then return "需要至少123格的正方形地圖。" end
 if not home(map) then return "未確認無極在場，未啟動。" end
 local ok,s=pcall(function() return map.Seed end)
 local seed=ok and type(s)=="string" and s~="" and #s<=96 and not s:find("[<>%c]") and s or "種子未讀到"
 if seed==candidate then seed=seed.."（建議種子）" end
 local T=X.g_emThingType
 local c={plants={Healroot=0,TreeGinkgo=0},examples={},transplant=rock and not clear,seed=seed,n=n,map=map,g=g,T=T,o=math.floor((n-121)/2)-1,types={T.Item,T.Plant,T.Npc,T.Building},movable={T.Item,T.Plant},
  mgr=X.ThingMgr.Instance,grassOnly=mode=="grass23",build=mode=="grass23" or mode=="build" or mode=="clear23" or mode=="build23",rock=rock,clear=clear,empty=0,scope=scope,strict=false,res={},fixed={},work={},taken={},proposed={},reasons={},
  used={tree=0,item=0,grass=0,rock=0},est={tree=0,item=0,grass=0,rock=0},coords={},by={rooms=0,wonders=0,outer=0},
  ready=0,had=0,done=0,pieces=0,shift=0,wait=0,index=1,now="等待解除暫停"}
 c.co=coroutine.create(function() scan(c) end)
 M.active=c
 return seed.."\n"..(c.build and (c.grassOnly and "只清施工區野草。" or c.clear and "預檢後只清草及普通岩。" or "已排程，預檢後自動施工。") or "已排程，只查詢不施工。").."關閉視窗並解除暫停，再到⑨ → ⑦查結果。"
end
function M:Smart22(op,scope)
 if op=="status" then return self.active and summary(self.active) or self.last or "尚未驗收。" end
 if op=="stop" then return self.active and finish("已停止，已完成部分保留。") or "沒有進行中的工程。" end
 if self.active then return "正在處理，未重複啟動。\n"..summary(self.active) end
 assert(op=="grass23" or op=="preview" or op=="build" or op=="survey23" or op=="clear23" or op=="build23")
 return start(op,scope)
end
local function step(c)
 if c.map~=X.World.Instance.map or not home(c.map) then return finish("地圖或無極已變動，已停止。") end
 if not c.scanned then
  local ok,err=coroutine.resume(c.co)
  if not ok then error(err) end
  if coroutine.status(c.co)~="dead" then return end
  c.scanned=true c.co=nil
  if not c.build then return finish("驗收完成，未動工。") end
  if #c.work==0 then return finish(c.clear and "無可清區，未動工。" or "沒有待建區，未動工。") end
  c.now="已預檢，準備揭霧及複查"
  return
 end
 if not c.strict then
  if not c.map.NoFog then c.map:SetNoFog() end
  c.strict=true
  return
 end
 if not c.map.NoFog then return finish("未能確認揭霧，已停止。") end
 if c.delay and c.delay>0 then c.delay=c.delay-1 return end
 local j=c.work[c.index]
 if not j then return finish(c.clear and "清場結束，沒有建造。" or "施工結束，略過區可稍後再查。") end
 c.now="複查 "..j.label
 danger(c)
 if j.dug then
  for _,k in ipairs(j.dug) do
   if not c.map:CheckGridWalkAble(k,true) then
    j.refresh=(j.refresh or 0)+1
    if j.refresh<=3 then c.now="等候岩格更新 "..j.label return end
    inc(c,"清岩後不通") c.index=c.index+1 return
   end
  end
 end
 local p,why=check(c,j)
 if p and #p.rock>0 then
  c.now="清岩 "..j.label
  if not j.understood and not j.dug then
   -- Deferred actor left. Capture the freshly inspected set and verify it on the next tick.
   j.understood={}
   for _,r in ipairs(p.rock) do j.understood[r.k]={r.id,r.name} end
   return
  end
  if quarry(c,j,p) then return end
  inc(c,"岩格有變")
 elseif c.clear and why=="無需清理" then
  if j.dug then c.done=c.done+1 end
 elseif p then
  c.now="施工 "..j.label
  perform(c,j,p)
 elseif (why=="人物動物" or why=="使用中") and (j.retry or 0)<2 then
  j.retry=(j.retry or 0)+1
  c.work[#c.work+1]=j
  if #c.work-c.index<3 then c.delay=12 end
 elseif why~="已有" then inc(c,why) end
 c.index=c.index+1
end
function M:OnStep(dt)
 if not dt or dt<=0 or (GameMain.IsLoading and GameMain:IsLoading()) then return end
 if self.active then
  local ok,err=pcall(step,self.active)
  if not ok and self.active then
   local c=self.active
   self.debug22=tostring(err)
   finish(c.now.."中斷，"..(c.strict and "勿存檔，重讀備份。" or "尚未施工。"))
  end
 elseif not self.loaded and not self.revealed and (self.tick or 0)<120 then
  self.tick=(self.tick or 0)+1
  if self.tick%10==0 then pcall(function()
   local w=X.World.Instance
   if num(w.DayCount)==0 and home(w.map) then
    if not w.map.NoFog then w.map:SetNoFog() end
    self.revealed=true
   end
  end) end
 end
end
function M:OnSave() return {interrupted=self.active~=nil and self.active.build} end
function M:OnLoad(d)
 self.loaded=true self.active=nil self.last=d and d.interrupted and "讀檔後已停工，請重新驗收。" or nil
end
function M:OnAfterLoad() self.loaded=true self.active=nil end
function M:OnLeave() self.active=nil self.last=nil self.tick=0 self.loaded=false self.revealed=false self.debug22=nil end
