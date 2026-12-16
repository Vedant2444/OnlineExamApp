-- Seed data for online_exam_portal (safe to re-run)
USE online_exam_portal;

-- Default admin account (password: admin123)
INSERT IGNORE INTO admin (username, password)
VALUES ('admin', 'admin123');

-- Sample Quizzes (only inserted if exams table is empty)
INSERT INTO exams (title, description, duration_minutes, passing_percentage, is_active)
SELECT 'General Knowledge Quiz', 'Quick general aptitude and trivia assessment.', 10, 50, 1
WHERE NOT EXISTS (SELECT 1 FROM exams);

INSERT INTO exams (title, description, duration_minutes, passing_percentage, is_active)
SELECT 'Java Basics Assessment', 'Core Java syntax, OOP concepts, and collections.', 15, 60, 1
WHERE (SELECT COUNT(*) FROM exams) = 1;

-- Sample Questions for Quiz 1 (only if questions table is empty)
INSERT INTO questions (exam_id, question, opt_a, opt_b, opt_c, opt_d, correct_opt)
SELECT e.id, 'If you overtake the person in 2nd place in a race, what position are you in?', '1st', '2nd', '3rd', 'Last', 'B'
FROM exams e
WHERE e.title = 'General Knowledge Quiz'
  AND NOT EXISTS (SELECT 1 FROM questions WHERE exam_id = e.id);

INSERT INTO questions (exam_id, question, opt_a, opt_b, opt_c, opt_d, correct_opt)
SELECT e.id, 'Which planet is known as the Red Planet?', 'Venus', 'Jupiter', 'Mars', 'Saturn', 'C'
FROM exams e
WHERE e.title = 'General Knowledge Quiz'
  AND (SELECT COUNT(*) FROM questions WHERE exam_id = e.id) = 1;

INSERT INTO questions (exam_id, question, opt_a, opt_b, opt_c, opt_d, correct_opt)
SELECT e.id, 'What is the time complexity of binary search on a sorted array?', 'O(n)', 'O(log n)', 'O(n log n)', 'O(1)', 'B'
FROM exams e
WHERE e.title = 'Java Basics Assessment'
  AND NOT EXISTS (SELECT 1 FROM questions WHERE exam_id = e.id);

INSERT INTO questions (exam_id, question, opt_a, opt_b, opt_c, opt_d, correct_opt)
SELECT e.id, 'Which keyword is used in Java to inherit a class?', 'implements', 'extends', 'inherits', 'super', 'B'
FROM exams e
WHERE e.title = 'Java Basics Assessment'
  AND (SELECT COUNT(*) FROM questions WHERE exam_id = e.id) = 1;

INSERT INTO questions (exam_id, question, opt_a, opt_b, opt_c, opt_d, correct_opt)
SELECT e.id, 'Which interface in Java Collections guarantees unique elements without duplicates?', 'List', 'Queue', 'Set', 'Map', 'C'
FROM exams e
WHERE e.title = 'Java Basics Assessment'
  AND (SELECT COUNT(*) FROM questions WHERE exam_id = e.id) = 2;
