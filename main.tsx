import ReactDOM from "react-dom/client";
import { BrowserRouter, Route, Routes } from "react-router-dom";
import { AuthProvider } from "./lib/auth";
import Landing from "./pages/Landing";
import Home from "./pages/Home";
import "./index.css";
ReactDOM.createRoot(document.getElementById("root")!).render(
  <AuthProvider><BrowserRouter><Routes>
    <Route path="/beranda" element={<Home />} />
    <Route path="*" element={<Landing />} />
  </Routes></BrowserRouter></AuthProvider>
);
