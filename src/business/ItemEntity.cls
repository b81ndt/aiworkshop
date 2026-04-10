/*------------------------------------------------------------------------
  File        : ItemEntity
  Purpose     : Business Entity for Item data access
  Syntax      : 
  Description : 
  Author(s)   : 
  Created     : 
  Notes       : 
----------------------------------------------------------------------*/

USING Progress.Lang.*.
USING OpenEdge.BusinessLogic.BusinessEntity.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS business.ItemEntity INHERITS BusinessEntity USE-WIDGET-POOL:
    
    /* Include dataset definition */
    {business/ItemDataset.i}
    
    /* Define data sources */
    DEFINE DATA-SOURCE srcItem FOR Item.
    
    /*------------------------------------------------------------------------------
     Purpose: Constructor for ItemEntity
     Notes:
    ------------------------------------------------------------------------------*/
    CONSTRUCTOR PUBLIC ItemEntity():
        SUPER(DATASET dsItem:HANDLE).

        VAR HANDLE[1] hDataSourceArray.
        VAR CHARACTER[1] cSkipListArray = [""].
        
        hDataSourceArray[1] = DATA-SOURCE srcItem:HANDLE.
        
        /* Data Source for each table in dataset */
        THIS-OBJECT:ProDataSource = hDataSourceArray.
        /* Skip-list entry for each table in dataset */
        THIS-OBJECT:SkipList = cSkipListArray.

        /* Explicitly attach data source with field mapping */
        /* Database fields: Itemnum, Onhand -> TT fields: ItemNum, OnHand */
        DATASET dsItem:GET-BUFFER-HANDLE("ttItem"):ATTACH-DATA-SOURCE(
            DATA-SOURCE srcItem:HANDLE,
            "ttItem.ItemNum,Item.Itemnum,ttItem.OnHand,Item.Onhand"
        ).
    END CONSTRUCTOR.
    
    /*------------------------------------------------------------------------------
     Purpose: Get item by number
     Notes:
    ------------------------------------------------------------------------------*/
    METHOD PUBLIC LOGICAL GetItemByNumber(INPUT ipiItemNum AS INTEGER, 
                                         OUTPUT DATASET dsItem):
        VAR CHARACTER cFilter.
        VAR LOGICAL lFound = FALSE.
        VAR INTEGER iRecordCount = 0.
        DEFINE BUFFER bItemCheck FOR Item.
        
        /* Verify database record exists here in the entity too */
        FIND bItemCheck WHERE bItemCheck.ItemNum = ipiItemNum NO-LOCK NO-ERROR.
        IF NOT AVAILABLE bItemCheck THEN DO:
             MESSAGE "DEBUG: ItemEntity - Item NOT found in DB via direct FIND" VIEW-AS ALERT-BOX.
             RETURN FALSE.
        END.

        /* Build filter for item number - ensuring it is just the WHERE clause if that's what base expects */
        cFilter = "WHERE Item.ItemNum = " + STRING(ipiItemNum).
        
        MESSAGE "DEBUG: ItemEntity - Using filter: " + cFilter VIEW-AS ALERT-BOX.
        
        /* Clear any existing data */
        DATASET dsItem:EMPTY-DATASET().
        
        /* Read data using filter */
        THIS-OBJECT:ReadData(cFilter).
        
        /* Check how many records are in temp-table */
        iRecordCount = 0.
        FOR EACH ttItem:
            iRecordCount = iRecordCount + 1.
        END.
        MESSAGE "DEBUG: ItemEntity - Records in temp-table after ReadData: " + STRING(iRecordCount) VIEW-AS ALERT-BOX.
        
        /* Check if item was found */
        lFound = CAN-FIND(FIRST ttItem).
        
        MESSAGE "DEBUG: ItemEntity - CAN-FIND result: " + STRING(lFound) VIEW-AS ALERT-BOX.
        
        RETURN lFound.
    END METHOD.
    
    /*------------------------------------------------------------------------------
     Purpose: Update item
     Notes:
    ------------------------------------------------------------------------------*/
    METHOD PUBLIC VOID UpdateItem(INPUT-OUTPUT DATASET dsItem):
        /* Update data in database */
        THIS-OBJECT:UpdateData(DATASET dsItem BY-REFERENCE).
    END METHOD.
    
    /*------------------------------------------------------------------------------
     Purpose: Validate item
     Notes: Business validation logic for item updates
    ------------------------------------------------------------------------------*/
    METHOD PUBLIC LOGICAL ValidateItem(INPUT DATASET dsItem):
        DEFINE BUFFER bItem FOR Item.
        VAR DECIMAL dTotal.
        
        /* Find the item in database to get current OnHand value */
        FIND bItem WHERE bItem.ItemNum = ttItem.ItemNum NO-LOCK NO-ERROR.
        
        IF NOT AVAILABLE bItem THEN DO:
            RETURN FALSE.
        END.
        
        /* Validate price is not empty */
        IF ttItem.Price = 0 THEN DO:
            RETURN FALSE.
        END.
        
        /* Validate total value onhand does not exceed 6000 */
        dTotal = bItem.OnHand * ttItem.Price.
        IF dTotal > 6000 THEN DO:
            RETURN FALSE.
        END.
        
        RETURN TRUE.
    END METHOD.
    
    /*------------------------------------------------------------------------------
     Purpose: Get validation error message
     Notes: Returns appropriate error message based on validation failure
    ------------------------------------------------------------------------------*/
    METHOD PUBLIC CHARACTER GetValidationErrorMessage(INPUT DATASET dsItem):
        DEFINE BUFFER bItem FOR Item.
        VAR DECIMAL dTotal.
        
        /* Find the item in database to get current OnHand value */
        FIND bItem WHERE bItem.ItemNum = ttItem.ItemNum NO-LOCK NO-ERROR.
        
        IF NOT AVAILABLE bItem THEN DO:
            RETURN "Item not found".
        END.
        
        /* Check price validation */
        IF ttItem.Price = 0 THEN DO:
            RETURN "Price cannot be empty".
        END.
        
        /* Check total value validation */
        dTotal = bItem.OnHand * ttItem.Price.
        IF dTotal > 6000 THEN DO:
            RETURN "Total value onhand will be " + STRING(dTotal) + ", should not be larger than 6000".
        END.
        
        RETURN "".
    END METHOD.
    
END CLASS.
