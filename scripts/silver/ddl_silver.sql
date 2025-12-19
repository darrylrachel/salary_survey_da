-- WORK_CITY (clean FIRST)
       CASE
            -- missing / placeholder
            WHEN work_city IS NULL
                OR TRIM(work_city) IN ('', '-----', 'N/A', 'n/a', 'Na')
                OR LOWER(work_city) LIKE '%prefer not%'
                OR LOWER(work_city) LIKE '%can''t share%'
            THEN 'N/A'

            -- remote / descriptive
            WHEN LOWER(work_city) LIKE '%remote%'
                OR LOWER(work_city) LIKE '%telecommute%'
                OR LOWER(work_city) LIKE '%home worker%'
            THEN 'Remote / Non-specific'

            ELSE TRIM(work_city)
       END AS work_city,

---------------------------------------------------
-- WORK_STATE (now references the cleaned city label)
       CASE
            -- state present, but city is missing/remote (using your cleaned outputs)
            WHEN work_state IS NOT NULL
                 AND (
                      -- mirror your cleaned city logic outcomes
                      (work_city IS NULL OR TRIM(work_city) IN ('', '-----', 'N/A', 'n/a', 'Na')
                          OR LOWER(work_city) LIKE '%prefer not%'
                          OR LOWER(work_city) LIKE '%can''t share%')
                      OR (LOWER(work_city) LIKE '%remote%'
                          OR LOWER(work_city) LIKE '%telecommute%'
                          OR LOWER(work_city) LIKE '%home worker%')
                 )
            THEN 'State present, city invalid'

            -- city present, but state missing
            WHEN work_state IS NULL
                 AND NOT (
                      work_city IS NULL OR TRIM(work_city) IN ('', '-----', 'N/A', 'n/a', 'Na')
                      OR LOWER(work_city) LIKE '%prefer not%'
                      OR LOWER(work_city) LIKE '%can''t share%'
                      OR LOWER(work_city) LIKE '%remote%'
                      OR LOWER(work_city) LIKE '%telecommute%'
                      OR LOWER(work_city) LIKE '%home worker%'
                 )
            THEN 'N/A'   -- kept as you chose

            -- invalid US state value (this is what your list actually checks)
            WHEN standardized_country = 'United States'
                 AND work_state IS NOT NULL
                 AND TRIM(work_state) NOT IN (
                     'Alabama','Alaska','Arizona','Arkansas','California','Colorado','Connecticut',
                     'Delaware','Florida','Georgia','Hawaii','Idaho','Illinois','Indiana','Iowa',
                     'Kansas','Kentucky','Louisiana','Maine','Maryland','Massachusetts','Michigan',
                     'Minnesota','Mississippi','Missouri','Montana','Nebraska','Nevada','New Hampshire',
                     'New Jersey','New Mexico','New York','North Carolina','North Dakota','Ohio',
                     'Oklahoma','Oregon','Pennsylvania','Rhode Island','South Carolina','South Dakota',
                     'Tennessee','Texas','Utah','Vermont','Virginia','Washington','West Virginia',
                     'Wisconsin','Wyoming','District of Columbia'
                 )
            THEN 'Invalid US state'

            ELSE TRIM(work_state)
       END AS work_state,

---------------------------------------------------
-- ===== years_experience_total bucket =====
       CASE
           WHEN years_experience_total LIKE '%year or less%' THEN '0-1'
           WHEN years_experience_total LIKE '%or more%' THEN
                CONCAT(
                    TRY_CONVERT(int, LEFT(years_experience_total, CHARINDEX(' ', years_experience_total) - 1)),
                    '+'
                )
           WHEN years_experience_total LIKE '% - %' THEN
                REPLACE(REPLACE(TRIM(years_experience_total), ' years', ''), ' year', '')
           WHEN years_experience_total LIKE '%-%' THEN
                REPLACE(
                    REPLACE(REPLACE(TRIM(years_experience_total), ' years', ''), ' year', ''),
                    '-', ' - '
                )
           ELSE NULL
       END AS years_exp_total_bucket,

       -- Min years (total)
       CASE
          WHEN years_experience_total LIKE '%year or less%' THEN 0
          WHEN years_experience_total LIKE '%or more%' THEN
            TRY_CONVERT(int, LEFT(years_experience_total, CHARINDEX(' ', years_experience_total) - 1))
          WHEN years_experience_total LIKE '% - %' THEN
            TRY_CONVERT(int, LEFT(TRIM(years_experience_total), CHARINDEX('-', years_experience_total) - 2))
          WHEN years_experience_total LIKE '%-%' THEN
            TRY_CONVERT(int, LEFT(TRIM(years_experience_total), CHARINDEX('-', years_experience_total) - 1))
          ELSE NULL
       END AS years_exp_total_min,

       -- Max years (total)
       CASE
          WHEN years_experience_total LIKE '%year or less%' THEN 1
          WHEN years_experience_total LIKE '%or more%' THEN NULL
          WHEN years_experience_total LIKE '% - %' THEN
               TRY_CONVERT(int,
                LEFT(
                    LTRIM(SUBSTRING(years_experience_total, CHARINDEX('-', years_experience_total) + 1, 50)),
                    CHARINDEX(' ', LTRIM(SUBSTRING(years_experience_total, CHARINDEX('-', years_experience_total) + 1, 50)) + ' ') - 1
                )
            )
          WHEN years_experience_total LIKE '%-%' THEN
               TRY_CONVERT(int,
                LEFT(
                    LTRIM(SUBSTRING(years_experience_total, CHARINDEX('-', years_experience_total) + 1, 50)),
                    CHARINDEX(' ', LTRIM(SUBSTRING(years_experience_total, CHARINDEX('-', years_experience_total) + 1, 50)) + ' ') - 1
                )
            )
          ELSE NULL
       END AS years_exp_total_max,

---------------------------------------------------
-- ===== years_experience_field bucket =====
       CASE
           WHEN years_experience_field LIKE '%year or less%' THEN '0-1'
           WHEN years_experience_field LIKE '%or more%' THEN
                CONCAT(
                    TRY_CONVERT(int, LEFT(years_experience_field, CHARINDEX(' ', years_experience_field) - 1)),
                    '+'
                )
           WHEN years_experience_field LIKE '% - %' THEN
                REPLACE(REPLACE(TRIM(years_experience_field), ' years', ''), ' year', '')
           WHEN years_experience_field LIKE '%-%' THEN
                REPLACE(
                    REPLACE(REPLACE(TRIM(years_experience_field), ' years', ''), ' year', ''),
                    '-', ' - '
                )
           ELSE NULL
       END AS years_exp_field_total_bucket,

       -- Min years (field)
       CASE
          WHEN years_experience_field LIKE '%year or less%' THEN 0
          WHEN years_experience_field LIKE '%or more%' THEN
            TRY_CONVERT(int, LEFT(years_experience_field, CHARINDEX(' ', years_experience_field) - 1))
          WHEN years_experience_field LIKE '% - %' THEN
            TRY_CONVERT(int, LEFT(TRIM(years_experience_field), CHARINDEX('-', years_experience_field) - 2))
          WHEN years_experience_field LIKE '%-%' THEN
            TRY_CONVERT(int, LEFT(TRIM(years_experience_field), CHARINDEX('-', years_experience_field) - 1))
          ELSE NULL
       END AS years_exp_field_total_min,

       -- Max years (field)
       CASE
          WHEN years_experience_field LIKE '%year or less%' THEN 1
          WHEN years_experience_field LIKE '%or more%' THEN NULL
          WHEN years_experience_field LIKE '% - %' THEN
               TRY_CONVERT(int,
                LEFT(
                    LTRIM(SUBSTRING(years_experience_field, CHARINDEX('-', years_experience_field) + 1, 50)),
                    CHARINDEX(' ', LTRIM(SUBSTRING(years_experience_field, CHARINDEX('-', years_experience_field) + 1, 50)) + ' ') - 1
                )
            )
          WHEN years_experience_field LIKE '%-%' THEN
               TRY_CONVERT(int,
                    LEFT(
                        LTRIM(SUBSTRING(years_experience_field, CHARINDEX('-', years_experience_field) + 1, 50)),
                        CHARINDEX(' ', LTRIM(SUBSTRING(years_experience_field, CHARINDEX('-', years_experience_field) + 1, 50)) + ' ') - 1
                    )
               )
          ELSE NULL
       END AS years_exp_field_total_max,

---------------------------------------------------
-- education
       CASE
           WHEN education_level IS NULL THEN 'N/A'
           WHEN education_level LIKE 'Professional degree (MD, JD, etc.)' THEN 'Professional degree'
           ELSE education_level
       END AS education_level,

-- gender
       CASE
            WHEN gender = 'Woman' THEN 'Female'
            WHEN gender = 'Man' THEN 'Male'
            WHEN gender = 'Other or prefer not to answer' THEN 'Other'
            WHEN gender IS NULL THEN 'N/A'
            ELSE gender
       END AS gender,

-- race
       CASE
           WHEN race LIKE 'Black %' THEN 'Black'
           WHEN race LIKE 'Asian %' THEN 'Asian'
           WHEN race LIKE 'Middle Eastern %' THEN 'Middle Eastern'
           WHEN race LIKE 'Hispanic, %' THEN 'Hispanic'
           WHEN race LIKE 'White, %' THEN 'White'
           WHEN race LIKE 'Native American %' THEN 'Native American'
           WHEN race LIKE 'Another option not listed here or prefer not to answer%' THEN 'N/A'
           WHEN race IS NULL THEN 'N/A'
           ELSE race
       END AS race
