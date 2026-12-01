-- weight
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 1
FROM parameter
WHERE LOWER(parameter_name) LIKE '%weight%'
AND LOWER(parameter_name) NOT LIKE '%grip strength%'
AND (procedure_id IS NULL OR SUBSTRING_INDEX(procedure_id, '_', -1) <> 'EXD');

-- images
INSERT INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 2
FROM parameter
WHERE SUBSTRING_INDEX(procedure_id, '_', -1)
    IN ('XRY', 'EMA', 'EML', 'EMO', 'EOL', 'MAA', 'EYE')
OR LOWER(parameter_name) LIKE '%image%';

-- brain
INSERT INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 3
FROM parameter
WHERE LOWER(parameter_name) REGEXP
    'brain|\\b(cerebellum|cerebral|hippocampus|thalamus|hypothalamus)\\b';

-- immune
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 4
FROM parameter
WHERE SUBSTRING_INDEX(procedure_id, '_', -1) = 'IMM'
OR LOWER(parameter_name) REGEXP
    '\\b(leukocytes?|lymphocytes?|monocytes?|neutrophils?|eosinophils?|macrophages?|b cell|nk)\\b';

-- cardiovascular
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 5
FROM parameter
WHERE (
    SUBSTRING_INDEX(procedure_id, '_', -1)
        IN ('ECG', 'ECH', 'HWT')
    OR LOWER(parameter_name) REGEXP
        'heart|\\b(cardiac|cardiovascular|aorta|aortic|atrium|atrial|pericardium|pericardial)\\b'
)
AND (procedure_id IS NULL OR SUBSTRING_INDEX(procedure_id, '_', -1) <> 'EXD');

-- bone
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 6
FROM parameter
WHERE (
    SUBSTRING_INDEX(procedure_id, '_', -1) = 'XRY'
    OR LOWER(parameter_name) REGEXP
        '\\b(bone|femur|tibia|vertebra|skull|rib|mineral)\\b'
)
AND LOWER(parameter_name) NOT LIKE '%marrow%'
AND LOWER(parameter_name) NOT LIKE '%optic nerve%'
AND LOWER(parameter_name) NOT LIKE '%corneal%'
AND LOWER(parameter_name) NOT LIKE '%normalised against tibia%';

-- metabolism
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 7
FROM parameter
WHERE (
    SUBSTRING_INDEX(procedure_id, '_', -1)
        IN ('IPG', 'INS', 'CAL')
    OR LOWER(parameter_name) REGEXP
        '\\b(glucose|insulin|cholesterol|triglycerides?)\\b'
)
AND (procedure_id IS NULL OR SUBSTRING_INDEX(procedure_id, '_', -1) <> 'EXD');

-- behaviour
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 8
FROM parameter
WHERE SUBSTRING_INDEX(procedure_id, '_', -1)
    IN ('OFD', 'YMZ', 'FEA', 'LDT', 'ACS')
    OR LOWER(parameter_name) REGEXP '\\bgait\\b'
);

-- Additional parameters from other pipelines

-- images
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 2
FROM parameter
WHERE procedure_id IS NULL
AND (
    SUBSTRING_INDEX(parameterId, '_', 2)
        IN ('ESLIM_006', 'M-G-P_006', 'ESLIM_014', 'M-G-P_014')
    OR SUBSTRING_INDEX(SUBSTRING_INDEX(parameterId, '_', 2), '_', -1)
        IN ('XRY', 'EMA', 'EML', 'EMO', 'EOL', 'MAA', 'EYE')
    OR LOWER(parameter_name) LIKE '%image%'
);

-- bone
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 6
FROM parameter
WHERE procedure_id IS NULL
AND (
    SUBSTRING_INDEX(parameterId, '_', 2)
        IN ('ESLIM_006', 'M-G-P_006')
    OR SUBSTRING_INDEX(SUBSTRING_INDEX(parameterId, '_', 2), '_', -1) = 'XRY'
    OR LOWER(parameter_name) REGEXP
        '\\b(bone|femur|tibia|vertebra|skull|rib|mineral)\\b'
)
AND LOWER(parameter_name) NOT LIKE '%marrow%'
AND LOWER(parameter_name) NOT LIKE '%optic nerve%'
AND LOWER(parameter_name) NOT LIKE '%corneal%'
AND LOWER(parameter_name) NOT LIKE '%normalised against tibia%';

-- immune
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 4
FROM parameter
WHERE procedure_id IS NULL
AND (
    SUBSTRING_INDEX(SUBSTRING_INDEX(parameterId, '_', 2), '_', -1)
        IN ('IMM', 'MLN', 'PBI', 'BMI')
    OR SUBSTRING_INDEX(parameterId, '_', 2) = 'ESLIM_018'
    OR LOWER(parameter_name) REGEXP
        '\\b(leukocytes?|lymphocytes?|monocytes?|neutrophils?|eosinophils?|macrophages?|b cell|nk)\\b'
);
-- cardiovascular
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 5
FROM parameter
WHERE procedure_id IS NULL
AND SUBSTRING_INDEX(SUBSTRING_INDEX(parameterId, '_', 2), '_', -1)
    IN ('ECG', 'ECH', 'HWT');

-- metabolism
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 7
FROM parameter
WHERE procedure_id IS NULL
AND SUBSTRING_INDEX(SUBSTRING_INDEX(parameterId, '_', 2), '_', -1)
    IN ('IPG', 'INS', 'CAL');


-- behaviour
INSERT IGNORE INTO parameter_group_membership (parameterId, group_id)
SELECT parameterId, 8
FROM parameter
WHERE procedure_id IS NULL
AND (
    SUBSTRING_INDEX(parameterId, '_', 2)
        IN ('ESLIM_007', 'M-G-P_007', 'ESLIM_011')
    OR SUBSTRING_INDEX(SUBSTRING_INDEX(parameterId, '_', 2), '_', -1)
        IN ('OFD', 'YMZ', 'FEA', 'LDT', 'ACS')
        OR LOWER(parameter_name) REGEXP '\\bgait\\b'
);


-- remove set up details
DELETE m FROM parameter_group_membership m
JOIN parameter p ON p.parameterId = m.parameterId
WHERE LOWER(p.parameter_name) REGEXP
'\\b(equipment|experimenter|date|comments?|operator|calibration|calibrated|software|anesthesia|anaesthesia|anesthetic|anaesthetic|manufacturer|model|protocol|id)\\b';

-- remove set up details from behaviour groups
DELETE m FROM parameter_group_membership m
JOIN parameter p ON p.parameterId = m.parameterId
WHERE m.group_id = 8
AND p.parameter_name REGEXP '^(Conditioning|Context|Cue):';
