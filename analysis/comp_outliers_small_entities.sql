-- Question: Bell-playbook screen — highest total compensation (wages +
--           retirement/health) positions at SMALL cities and special districts,
--           where big pay packages have the least justification and least press
--           scrutiny. City of Bell (pop ~35k) paid its manager ~$800k in 2010.
-- Tables:   pay_city_2024, pay_specialdistrict_2024
-- Date:     2026-07-18 (Claude)
SELECT 'city' AS kind, EmployerName, Position,
       TotalWages, TotalRetirementAndHealthContribution AS benefits,
       TotalWages + COALESCE(TotalRetirementAndHealthContribution, 0) AS total_comp,
       EmployerPopulation AS population
FROM pay_city_2024
WHERE TRY_CAST(EmployerPopulation AS BIGINT) BETWEEN 1 AND 50000
  AND TotalWages IS NOT NULL
UNION ALL
SELECT 'special district', EmployerName, Position,
       TotalWages, TotalRetirementAndHealthContribution,
       TotalWages + COALESCE(TotalRetirementAndHealthContribution, 0),
       NULL
FROM pay_specialdistrict_2024
WHERE TotalWages IS NOT NULL
ORDER BY total_comp DESC
LIMIT 25;
