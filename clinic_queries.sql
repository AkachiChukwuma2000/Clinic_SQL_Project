SELECT * FROM patients;
SELECT a.appointment_id, a.scheduled_date, a.scheduled_time, a.status,
       p.first_name, p.last_name,
       pr.name AS provider_name, pr.specialty
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN providers pr ON a.provider_id = pr.provider_id
ORDER BY a.scheduled_date, a.scheduled_time;
SELECT status, COUNT(*) AS count
FROM appointments
GROUP BY status;
SELECT
  SUM(CASE WHEN status='no-show' THEN 1 ELSE 0 END) AS no_show_count,
  COUNT(*) AS total_appointments,
  ROUND(100.0 * SUM(CASE WHEN status='no-show' THEN 1 ELSE 0 END)/COUNT(*),2) AS no_show_rate_pct
FROM appointments;
SELECT pr.name, pr.specialty, COUNT(*) AS appointments
FROM providers pr
JOIN appointments a ON pr.provider_id = a.provider_id
GROUP BY pr.provider_id;
SELECT DAYNAME(scheduled_date) AS day_of_week,
       COUNT(*) AS total,
       SUM(status='no-show') AS no_shows,
       ROUND(100.0 * SUM(status='no-show')/COUNT(*),2) AS no_show_pct
FROM appointments
GROUP BY day_of_week
ORDER BY FIELD(day_of_week,'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday');
SELECT ROUND(AVG(DATEDIFF(scheduled_date, DATE(created_at))),2) AS avg_lead_days
FROM appointments;
SELECT diagnosis, COUNT(*) AS occurrences
FROM visits
GROUP BY diagnosis
ORDER BY occurrences DESC;
SELECT outcome, COUNT(*) AS count
FROM visits
GROUP BY outcome;
SELECT treatment,
       SUM(CASE WHEN outcome='recovered' THEN 1 ELSE 0 END) AS recovered_count,
       COUNT(*) AS total_visits,
       ROUND(100.0 * SUM(CASE WHEN outcome='recovered' THEN 1 ELSE 0 END)/COUNT(*),2) AS recovered_pct
FROM visits
GROUP BY treatment
ORDER BY recovered_pct DESC;
SELECT patient_id, first_name, last_name,
       TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) AS age,
       CASE
         WHEN TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) < 18 THEN 'child'
         WHEN TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) BETWEEN 18 AND 35 THEN '18-35'
         WHEN TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) BETWEEN 36 AND 55 THEN '36-55'
         ELSE '56+' END AS age_group
FROM patients;
SELECT p.patient_id, p.first_name, p.last_name, COUNT(a.appointment_id) AS appt_count
FROM patients p
LEFT JOIN appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id
ORDER BY appt_count DESC;
SELECT SUM(amount) AS total_billed,
       SUM(CASE WHEN paid=FALSE THEN amount ELSE 0 END) AS unpaid_amount
FROM billing;
SELECT ROUND(AVG(b.amount),2) AS avg_bill
FROM billing b;
SELECT ROUND(AVG(DATEDIFF(v.visit_date, a.scheduled_date)),2) AS avg_days_from_appt_to_visit
FROM visits v
JOIN appointments a ON v.appointment_id = a.appointment_id
WHERE a.status='attended';
SELECT pr.provider_id, pr.name,
       SUM(CASE WHEN v.outcome='recovered' THEN 1 ELSE 0 END) AS recovered_count,
       COUNT(v.visit_id) AS total_visits,
       ROUND(100.0 * SUM(CASE WHEN v.outcome='recovered' THEN 1 ELSE 0 END)/COUNT(v.visit_id),2) AS recovered_pct
FROM providers pr
JOIN appointments a ON pr.provider_id = a.provider_id
JOIN visits v ON a.appointment_id = v.appointment_id
GROUP BY pr.provider_id
ORDER BY recovered_pct DESC;
SELECT v.visit_date,
       COUNT(*) AS daily_visits,
       SUM(COUNT(*)) OVER (ORDER BY v.visit_date) AS cumulative_visits
FROM visits v
GROUP BY v.visit_date
ORDER BY v.visit_date;
SELECT p.patient_id, p.first_name, p.last_name,
       SUM(CASE WHEN a.status='no-show' THEN 1 ELSE 0 END) AS no_show_count
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id
HAVING no_show_count > 1;
SELECT DATE_FORMAT(paid_date, '%Y-%m') AS month,
       SUM(amount) AS total_paid
FROM billing
WHERE paid=TRUE
GROUP BY month
ORDER BY month;
SELECT a.appointment_id, a.scheduled_date, a.status, p.first_name, p.last_name
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
LEFT JOIN visits v ON a.appointment_id = v.appointment_id
WHERE a.status='attended' AND v.visit_id IS NULL;
