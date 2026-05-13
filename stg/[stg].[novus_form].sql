CREATE OR ALTER VIEW [stg].[novus_form]
AS
WITH item_data AS
(
    SELECT
        novus_form_header.form_Instance_Id      AS form_id,
        novus_form_header.Source_system_key     AS stow_id,
        JSON_VALUE(
            novus_form_header.form_json,
            '$.templateFormCode'
        )                                       AS template_form_code,
        extracted_items.itemLabelText,
        extracted_items.itemValue,
        extracted_items.formItemId,
        ROW_NUMBER() OVER
        (
            PARTITION BY
                novus_form_header.form_Instance_Id,
                extracted_items.itemLabelText
            ORDER BY
                extracted_items.formItemId
        ) AS row_number_per_label
    FROM novus_form_header
    CROSS APPLY stg.form_item_quantity(
        novus_form_header.form_json
    ) AS extracted_items
    WHERE
        extracted_items.itemLabelText IN
        (
            'Item',
            'Select Plant',
            'Quantity'
        )
),
supervisor_data AS
(
    SELECT
        novus_form_header.form_Instance_Id AS form_id,
        extracted_items.itemValue          AS gcis_supervisor
    FROM novus_form_header
    CROSS APPLY stg.form_item_quantity(
        novus_form_header.form_json
    ) AS extracted_items
    WHERE extracted_items.itemLabelText = 'GCIS Supervisor'
),
signature_data AS
(
    SELECT
        novus_form_header.form_Instance_Id AS form_id,
        CASE
            WHEN extracted_items.itemValue IS NOT NULL
             AND extracted_items.itemValue <> ''
            THEN 1
            ELSE 0
        END AS has_signature
    FROM novus_form_header
    CROSS APPLY stg.form_item_quantity(
        novus_form_header.form_json
    ) AS extracted_items
    WHERE extracted_items.itemLabelText = 'GCIS Worker Signature'
)
SELECT
    item_rows.stow_id,
    item_rows.form_id,

    /* ===== SOR ===== */
    CASE
        /* WP17：'-' 前是 code */
        WHEN item_rows.template_form_code = 'WP17_GCIS_REQUEST_FORM'
         AND CHARINDEX(' - ', item_rows.itemValue) > 0
        THEN
            LTRIM(RTRIM(
                SUBSTRING(
                    item_rows.itemValue,
                    1,
                    CHARINDEX(' - ', item_rows.itemValue) - 1
                )
            ))

        /* 非 WP17：原逻辑 */
        WHEN CHARINDEX('~', item_rows.itemValue) > 0 THEN
            LTRIM(RTRIM(
                SUBSTRING(
                    item_rows.itemValue,
                    1,
                    CHARINDEX('~', item_rows.itemValue) - 1
                )
            ))
        WHEN CHARINDEX('[', item_rows.itemValue) > 0
         AND CHARINDEX(']', item_rows.itemValue) > CHARINDEX('[', item_rows.itemValue)
        THEN
            SUBSTRING(
                item_rows.itemValue,
                CHARINDEX('[', item_rows.itemValue) + 1,
                CHARINDEX(']', item_rows.itemValue)
                - CHARINDEX('[', item_rows.itemValue) - 1
            )
        ELSE item_rows.itemValue
    END AS sor,

    /* ===== Item Description ===== */
    CASE
        /* WP17：'-' 后是 description */
        WHEN item_rows.template_form_code = 'WP17_GCIS_REQUEST_FORM'
         AND CHARINDEX(' - ', item_rows.itemValue) > 0
        THEN
            LTRIM(RTRIM(
                SUBSTRING(
                    item_rows.itemValue,
                    CHARINDEX(' - ', item_rows.itemValue) + 3,
                    LEN(item_rows.itemValue)
                )
            ))

        /* 非 WP17：原逻辑 */
        WHEN CHARINDEX('~', item_rows.itemValue) > 0 THEN
            LTRIM(RTRIM(
                SUBSTRING(
                    item_rows.itemValue,
                    CHARINDEX('~', item_rows.itemValue) + 1,
                    LEN(item_rows.itemValue)
                )
            ))
        WHEN CHARINDEX('[', item_rows.itemValue) > 0
         AND CHARINDEX(']', item_rows.itemValue) > CHARINDEX('[', item_rows.itemValue)
        THEN
            LTRIM(RTRIM(
                REPLACE(
                    SUBSTRING(
                        item_rows.itemValue,
                        CHARINDEX(']', item_rows.itemValue) + 1,
                        LEN(item_rows.itemValue)
                    ),
                    '[]',
                    ''
                )
            ))
        ELSE NULL
    END AS item_description,

    quantity_rows.itemValue AS quantity,

    CASE
        WHEN ISNULL(signature_data.has_signature, 0) = 1
        THEN 'True'
        ELSE 'False'
    END AS has_signature,

    supervisor_data.gcis_supervisor

FROM item_data AS item_rows
INNER JOIN item_data AS quantity_rows
    ON  item_rows.form_id = quantity_rows.form_id
    AND item_rows.row_number_per_label = quantity_rows.row_number_per_label
LEFT JOIN signature_data
    ON item_rows.form_id = signature_data.form_id
LEFT JOIN supervisor_data
    ON item_rows.form_id = supervisor_data.form_id
WHERE
(
    item_rows.template_form_code = 'WP17_GCIS_REQUEST_FORM'
    AND item_rows.itemLabelText = 'Select Plant'
    AND quantity_rows.itemLabelText = 'Quantity'
)
OR
(
    (
        item_rows.template_form_code IS NULL
        OR item_rows.template_form_code <> 'WP17_GCIS_REQUEST_FORM'
    )
    AND item_rows.itemLabelText = 'Item'
    AND quantity_rows.itemLabelText = 'Quantity'
);
GO