
import { createClient } from '@insforge/sdk';
import dotenv from 'dotenv';
dotenv.config();

const url = process.env.VITE_INSFORGE_URL;
const key = process.env.VITE_INSFORGE_ANON_KEY;

if (!url || !key) {
    console.error("Missing credentials");
    process.exit(1);
}

const client = createClient({ baseUrl: url, anonKey: key });

async function test() {
    try {
        console.log("Testing connection...");
        const { data, error } = await client.from('bookings').select('*').limit(1);
        if (error) {
            console.error("Connection failed:", error);
        } else {
            console.log("Connection successful! Data:", data);
        }
    } catch (e) {
        console.error("Exception:", e);
    }
}

test();
