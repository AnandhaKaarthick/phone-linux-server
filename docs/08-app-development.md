# 08 - Mobile App Development & Device Testing Workflow

One of the key engineering milestones of this project is leveraging our multi-device strategy: using our server phone for hosting backend APIs while using a secondary mobile device for app development and testing.

---

## 1. Development Options: Web vs Hybrid vs Native
When transitioning a web project into a mobile application:

| Framework | Technology | Pros | Best For |
| :--- | :--- | :--- | :--- |
| **React + Vite (PWA)** | HTML, CSS, JavaScript / TS | Fastest transition from web code; installable via browser | Web applications needing instant mobile layout |
| **CapacitorJS** | Web wrapper (Native runtime) | Direct bridge to Android native APIs without rewriting React code | Packaging existing web apps into standard `.apk` files |
| **Expo / React Native** | JavaScript / React Native | True native UI components, high performance | Dedicated cross-platform mobile apps |
| **Flutter** | Dart | High-performance custom rendering | Complex native UI animations |

---

## 2. Viewing Local Web Projects on Phone Without Deploying
During development, you don't need to rebuild or deploy your app to preview it on your smartphone:

### Option 1: Expose Vite Dev Server to Network
On your laptop in your React/Vite project directory:
```bash
npm run dev -- --host
```
The `--host` flag instructs Vite to bind to `0.0.0.0` instead of `localhost`. The terminal displays:
```
  VITE v5.x.x  ready in 240 ms

  ➜  Local:   http://localhost:5173/
  ➜  Network: http://192.168.1.105:5173/
```
Open `http://192.168.1.105:5173` in your smartphone's browser (both connected to the same Wi-Fi/Hotspot) to preview changes live with Hot Module Replacement (HMR)!

### Option 2: Live Tunneling via Cloudflare
If you are at college and your laptop is on a separate network:
```bash
cloudflared tunnel --url http://localhost:5173
```
Open the generated HTTPS URL on any mobile device anywhere!

---

## 3. Expo Go Workflow (React Native)
For React Native applications:

1. **Install Expo Go** from Google Play Store on your mobile testing device.
2. **Start Dev Server on Laptop**:
   ```bash
   npx create-expo-app MyMobileApp
   cd MyMobileApp
   npx expo start
   ```
3. A large QR code appears in your laptop terminal.
4. Open the **Expo Go** app on your phone and tap **Scan QR Code**.
5. Your React Native application builds and streams directly onto the device in seconds with live reloading!

---

## 4. Connecting Mobile Frontend to Phone Server Backend
In your mobile application code, connect to your phone server's API:

```javascript
// Development on same local network:
const API_BASE_URL = "http://192.168.1.150:8080/api";

// Production / Remote access anywhere:
// const API_BASE_URL = "https://your-tunnel-url.trycloudflare.com/api";

export async function fetchVisitors() {
  try {
    const response = await fetch(`${API_BASE_URL}/names`);
    return await response.json();
  } catch (error) {
    console.error("Failed to connect to phone server:", error);
    return [];
  }
}
```
This architecture decouples frontend mobile client development from your self-hosted smartphone backend!
