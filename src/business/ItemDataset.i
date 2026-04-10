/* Define temp-table for Item */
DEFINE TEMP-TABLE ttItem BEFORE-TABLE bttItem
    FIELD ItemNum      AS INTEGER    FORMAT "zzzzzzzzz9" INITIAL "0" LABEL "Item Num"
    FIELD ItemName     AS CHARACTER  FORMAT "x(25)"       INITIAL ""    LABEL "Item Name"
    FIELD CatPage      AS INTEGER    FORMAT ">>9"         INITIAL "0"   LABEL "Cat Page"
    FIELD Price        AS DECIMAL    FORMAT "->,>>>,>>9.99" INITIAL "0" LABEL "Price"
    FIELD CatDescription AS CHARACTER FORMAT "X(200)"      INITIAL ""    LABEL "Cat-Description"
    FIELD OnHand       AS INTEGER    FORMAT "->>>>9"      INITIAL "0"   LABEL "On Hand"
    FIELD Allocated    AS INTEGER    FORMAT "->>>>9"      INITIAL "0"   LABEL "Allocated"
    FIELD ReOrder      AS INTEGER    FORMAT "->>>>9"      INITIAL "0"   LABEL "Re Order"
    INDEX idxItemNum AS UNIQUE PRIMARY ItemNum.

/* Define dataset for Item */
DEFINE DATASET dsItem FOR ttItem.
