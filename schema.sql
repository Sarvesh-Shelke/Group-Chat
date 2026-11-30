-- Experiment 6 (SQL): Group Chat database in MySQL, normalised to 3NF
DROP DATABASE IF EXISTS group_chat;
CREATE DATABASE group_chat;
USE group_chat;

-- Normalisation: users, chat_groups and messages are separate tables.
-- group_members resolves the many-to-many relation between users and groups.
CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(100) NOT NULL UNIQUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE chat_groups (
  group_id INT AUTO_INCREMENT PRIMARY KEY,
  group_name VARCHAR(100) NOT NULL,
  created_by INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (created_by) REFERENCES users(user_id)
);

CREATE TABLE group_members (
  group_id INT NOT NULL,
  user_id INT NOT NULL,
  joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (group_id, user_id),
  FOREIGN KEY (group_id) REFERENCES chat_groups(group_id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE messages (
  message_id INT AUTO_INCREMENT PRIMARY KEY,
  group_id INT NOT NULL,
  sender_id INT NOT NULL,
  content TEXT NOT NULL,
  sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (group_id) REFERENCES chat_groups(group_id) ON DELETE CASCADE,
  FOREIGN KEY (sender_id) REFERENCES users(user_id)
);

-- Sample data
INSERT INTO users (username, email) VALUES
  ('asha', 'asha@example.com'), ('ravi', 'ravi@example.com'), ('meera', 'meera@example.com');

INSERT INTO chat_groups (group_name, created_by) VALUES ('Project Team', 1), ('Friends', 2);

INSERT INTO group_members (group_id, user_id) VALUES (1,1),(1,2),(1,3),(2,2),(2,3);

INSERT INTO messages (group_id, sender_id, content) VALUES
  (1, 1, 'Hi team, meeting at 5 PM'),
  (1, 2, 'Sure, I will join'),
  (2, 3, 'Anyone up for a movie?');

-- Querying + joining tables: all messages with sender and group name
SELECT g.group_name, u.username, m.content, m.sent_at
FROM messages m
JOIN users u ON m.sender_id = u.user_id
JOIN chat_groups g ON m.group_id = g.group_id
ORDER BY m.sent_at;

-- Members of each group
SELECT g.group_name, GROUP_CONCAT(u.username) AS members
FROM chat_groups g
JOIN group_members gm ON g.group_id = gm.group_id
JOIN users u ON gm.user_id = u.user_id
GROUP BY g.group_id;

-- Message count per user (LEFT JOIN keeps users with 0 messages)
SELECT u.username, COUNT(m.message_id) AS total_messages
FROM users u LEFT JOIN messages m ON u.user_id = m.sender_id
GROUP BY u.user_id;

-- Business logic: stored procedure to post a message only if sender is a member
DELIMITER //
CREATE PROCEDURE post_message(IN p_group INT, IN p_user INT, IN p_text TEXT)
BEGIN
  IF EXISTS (SELECT 1 FROM group_members WHERE group_id = p_group AND user_id = p_user) THEN
    INSERT INTO messages (group_id, sender_id, content) VALUES (p_group, p_user, p_text);
  ELSE
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User is not a member of this group';
  END IF;
END //
DELIMITER ;

CALL post_message(1, 3, 'Hello from Meera');
