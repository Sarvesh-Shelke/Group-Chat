# Full Stack Lab - Experiments 4, 5, 6

Project: Live Customer Support Chat (Exp 4 + 5) and Group Chat database (Exp 6).

## Exp 5 - Backend (Node + Express + Socket.io)
cd exp5-node-backend && npm install && npm start      -> http://localhost:5000

## Exp 4 - Frontend (React + Redux)
cd exp4-react-frontend && npm install && npm run dev  -> http://localhost:5173
Open in two browser tabs: join as "Customer" in one and "Support Agent" in the other.

## Exp 6 - SQL (MySQL)
mysql -u root -p < exp6-database/sql/schema.sql

## Exp 6 - NoSQL (MongoDB + Mongoose)
Start MongoDB, then: cd exp6-database/mongo && npm install && npm start  -> http://localhost:5001
Quick test:
curl -X POST localhost:5001/api/users -H "Content-Type: application/json" -d '{"username":"asha","email":"a@x.com"}'
