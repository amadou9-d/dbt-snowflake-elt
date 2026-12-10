WITH source AS (
    SELECT *
    FROM {{ source('olist_raw', 'olist_order_reviews') }}
),

renamed AS (
    SELECT
        review_id,
        order_id,
        TRY_TO_NUMBER(review_score)               AS review_score,
        review_comment_title,
        review_comment_message,
        TRY_TO_TIMESTAMP(review_creation_date)    AS review_created_at,
        TRY_TO_TIMESTAMP(review_answer_timestamp) AS review_answered_at
    FROM source
)

SELECT *
FROM renamed