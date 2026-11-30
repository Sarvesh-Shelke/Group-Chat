// Experiment 6 (NoSQL): Group Chat using MongoDB + Mongoose + Express + Socket.io
const express = require("express");
const http = require("http");
const cors = require("cors");
const mongoose = require("mongoose");
const { Server } = require("socket.io");
const { User, Group, Message } = require("./models");

const app = express();
app.use(cors());
app.use(express.json());
const server = http.createServer(app);
const io = new Server(server, { cors: { origin: "*" } });

// Create database (auto-created on first write) and connect
mongoose
  .connect("mongodb://127.0.0.1:27017/group_chat")
  .then(() => console.log("MongoDB connected"))
  .catch((err) => console.error(err));

// ---------- CRUD: Users ----------
app.post("/api/users", async (req, res) => {            // Create
  try { res.status(201).json(await User.create(req.body)); }
  catch (e) { res.status(400).json({ error: e.message }); }
});
app.get("/api/users", async (req, res) => res.json(await User.find()));          // Read
app.put("/api/users/:id", async (req, res) =>                                    // Update
  res.json(await User.findByIdAndUpdate(req.params.id, req.body, { new: true })));
app.delete("/api/users/:id", async (req, res) => {                               // Delete
  await User.findByIdAndDelete(req.params.id);
  res.json({ ok: true });
});

// ---------- Groups ----------
app.post("/api/groups", async (req, res) => res.status(201).json(await Group.create(req.body)));
app.get("/api/groups", async (req, res) => res.json(await Group.find().populate("members", "username")));
app.post("/api/groups/:id/join", async (req, res) => {
  const g = await Group.findByIdAndUpdate(
    req.params.id, { $addToSet: { members: req.body.userId } }, { new: true }
  );
  res.json(g);
});

// ---------- Messages ----------
app.get("/api/groups/:id/messages", async (req, res) =>
  res.json(await Message.find({ group: req.params.id }).populate("sender", "username").sort("sentAt")));

// ---------- Socket.io: group rooms ----------
io.on("connection", (socket) => {
  socket.on("joinGroup", (groupId) => socket.join(groupId));

  socket.on("groupMessage", async ({ groupId, senderId, content }) => {
    const msg = await Message.create({ group: groupId, sender: senderId, content });
    const populated = await msg.populate("sender", "username");
    io.to(groupId).emit("groupMessage", populated);
  });
});

server.listen(5001, () => console.log("Group chat server on http://localhost:5001"));
