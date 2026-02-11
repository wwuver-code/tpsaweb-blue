# TPSA - Destination Management Company Platform
## Implementation Guide for Global Client Access

---

## 🌍 Overview

This guide outlines the development of Touring Places South Africa (TPSA) into a comprehensive Destination Management Company (DMC) platform with infrastructure for serving global clients.

---

## 🎯 Core DMC Services

### 1. **Airport Services**
- VIP Meet & Greet
- Private & Shared Transfers
- Multi-lingual Drivers
- Flight Tracking
- Lost Luggage Assistance
- Fast-track Immigration (where available)

### 2. **Accommodation Management**
- Hotel Contracting & Negotiation
- Luxury Hotels, Boutique Lodges, Safari Camps
- Competitive Net Rates for Partners
- Quality Assurance Programs
- Emergency Accommodation Support

### 3. **Ground Transportation**
- Luxury Coach Services
- Private Vehicle Fleet
- 4x4 Safari Vehicles
- Specialized Transport (wheelchair accessible)
- Professional Drivers (PDP licensed)
- GPS Tracking & Safety Systems

### 4. **Tour Services**
- Licensed Professional Guides
- Customized Itineraries
- Group & FIT Handling
- Multi-day Safari Packages
- Cultural & Heritage Tours
- Adventure Activities

### 5. **MICE Services** (Meetings, Incentives, Conferences, Events)
- Conference Logistics
- Team Building Activities
- Gala Dinners & Events
- Venue Sourcing & Management
- Audio-Visual Support
- Delegate Management

### 6. **Additional Services**
- Restaurant Reservations
- Wine Estate Tours
- Marine Activities (Whale Watching, Shark Diving)
- Hot Air Balloon Rides
- Helicopter Tours
- Photography Services
- Medical Tourism Support

---

## 🔧 Technical Infrastructure

### Backend Architecture

#### Database Schema Extensions

```sql
-- Partner Management
CREATE TABLE partners (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_name VARCHAR(255) NOT NULL,
  partner_type VARCHAR(50), -- 'travel_agency', 'tour_operator', 'ota', 'corporate'
  country VARCHAR(100),
  contact_person VARCHAR(255),
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(50),
  commission_rate DECIMAL(5,2),
  credit_limit DECIMAL(12,2),
  payment_terms INTEGER, -- days
  status VARCHAR(20) DEFAULT 'active',
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Service Inventory
CREATE TABLE services (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  service_type VARCHAR(50), -- 'transfer', 'accommodation', 'tour', 'activity'
  name VARCHAR(255) NOT NULL,
  description TEXT,
  location VARCHAR(255),
  duration INTEGER, -- in minutes
  capacity INTEGER,
  net_price DECIMAL(10,2),
  rack_price DECIMAL(10,2),
  currency VARCHAR(3) DEFAULT 'ZAR',
  availability_type VARCHAR(20), -- 'daily', 'seasonal', 'request'
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Bookings Extended
CREATE TABLE dmc_bookings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  booking_reference VARCHAR(20) UNIQUE,
  partner_id UUID REFERENCES partners(id),
  client_name VARCHAR(255),
  client_email VARCHAR(255),
  arrival_date DATE,
  departure_date DATE,
  pax_count INTEGER,
  booking_status VARCHAR(20), -- 'confirmed', 'pending', 'cancelled'
  total_amount DECIMAL(12,2),
  currency VARCHAR(3),
  payment_status VARCHAR(20),
  special_requests TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  confirmed_at TIMESTAMP
);

-- Booking Items (Services within a booking)
CREATE TABLE booking_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  booking_id UUID REFERENCES dmc_bookings(id),
  service_id UUID REFERENCES services(id),
  service_date DATE,
  pax_count INTEGER,
  unit_price DECIMAL(10,2),
  total_price DECIMAL(10,2),
  status VARCHAR(20),
  supplier_confirmation VARCHAR(100)
);

-- Quotations
CREATE TABLE quotations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  quote_reference VARCHAR(20) UNIQUE,
  partner_id UUID REFERENCES partners(id),
  client_name VARCHAR(255),
  travel_dates VARCHAR(100),
  pax_count INTEGER,
  itinerary JSONB,
  total_amount DECIMAL(12,2),
  valid_until DATE,
  status VARCHAR(20), -- 'draft', 'sent', 'accepted', 'expired'
  created_by UUID REFERENCES profiles(id),
  created_at TIMESTAMP DEFAULT NOW()
);

-- Suppliers
CREATE TABLE suppliers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  category VARCHAR(50), -- 'hotel', 'transport', 'activity', 'guide'
  contact_person VARCHAR(255),
  email VARCHAR(255),
  phone VARCHAR(50),
  payment_terms INTEGER,
  commission_offered DECIMAL(5,2),
  rating DECIMAL(3,2),
  is_preferred BOOLEAN DEFAULT FALSE
);

-- Vehicles
CREATE TABLE vehicles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  registration VARCHAR(50) UNIQUE,
  type VARCHAR(50), -- 'sedan', 'suv', '4x4', 'coach'
  capacity INTEGER,
  is_available BOOLEAN DEFAULT TRUE,
  last_service_date DATE,
  gps_device_id VARCHAR(100)
);

-- Guides
CREATE TABLE guides (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255),
  languages VARCHAR(255)[], -- Array of languages
  specializations VARCHAR(100)[],
  license_number VARCHAR(100),
  phone VARCHAR(50),
  email VARCHAR(255),
  rating DECIMAL(3,2),
  is_available BOOLEAN DEFAULT TRUE
);
```

---

### API Endpoints Structure

```typescript
// Partner Portal API
/api/partners
  POST /register          // Partner registration
  POST /login             // Partner authentication
  GET /profile            // Get partner details
  PUT /profile            // Update profile

/api/bookings
  POST /create            // Create new booking
  GET /list               // List all bookings
  GET /:id                // Get booking details
  PUT /:id/status         // Update booking status
  POST /:id/cancel        // Cancel booking

/api/quotations
  POST /create            // Create quotation
  GET /list               // List quotations
  GET /:id                // Get quotation PDF
  POST /:id/convert       // Convert to booking

/api/services
  GET /search             // Search available services
  GET /categories         // Get service categories
  GET /:id                // Get service details
  POST /availability      // Check availability

/api/reports
  GET /bookings           // Booking reports
  GET /revenue            // Revenue reports
  GET /partner-activity   // Partner activity

/api/payments
  POST /invoice           // Generate invoice
  GET /statement          // Get account statement
  POST /process           // Process payment
```

---

## 🌐 Partner Portal Features

### For Travel Agents & Tour Operators

#### 1. **Booking Management**
- Real-time availability checking
- Instant confirmation for confirmed services
- On-request booking handling
- Multi-service booking creation
- Amendment and cancellation management

#### 2. **Quotation System**
- Drag-and-drop itinerary builder
- Multi-currency pricing
- PDF generation with branding
- Client-facing proposal portal
- Quote tracking and conversion analytics

#### 3. **Inventory Access**
- Comprehensive service catalog
- Detailed descriptions and images
- Net rates and rack rates
- Seasonal pricing
- Availability calendars

#### 4. **Financial Management**
- Credit account facility
- Invoice generation
- Statement downloads
- Payment processing (PayPal, Stripe, bank transfer)
- Commission tracking

#### 5. **Reporting & Analytics**
- Booking history
- Revenue reports
- Top-selling products
- Client demographics
- Seasonal trends

---

## 💼 White-Label Solution

### Features:
- Partner-branded booking platform
- Custom domain support
- Logo and color scheme customization
- Email template branding
- API integration for seamless connectivity

---

## 🔐 Security & Compliance

### Data Protection
- GDPR compliance
- PCI DSS for payment processing
- SSL encryption
- Two-factor authentication
- Role-based access control

### Industry Compliance
- SATSA (Southern Africa Tourism Services Association) membership
- IATA accreditation
- Tourism grading certification
- Liability insurance
- Professional indemnity insurance

---

## 📱 Multi-Channel Access

### Web Platform
- Responsive design
- Progressive Web App (PWA)
- Multi-language support
- Multi-currency display

### Mobile Apps
- iOS and Android native apps
- Offline booking management
- Push notifications
- GPS tracking for transfers

### API Integration
- RESTful API
- Webhook support
- XML/JSON data formats
- Real-time synchronization

---

## 🌍 Market Segmentation

### Target Markets
1. **Europe** - UK, Germany, France, Netherlands, Scandinavia
2. **Americas** - USA, Canada, Brazil
3. **Asia-Pacific** - Australia, Japan, China, India
4. **Middle East** - UAE, Saudi Arabia
5. **Africa** - African diaspora, regional tourism

### Marketing Channels
- Trade shows (ITB Berlin, WTM London, ASTA)
- B2B partnerships
- Online travel platforms integration
- Direct sales team
- Digital marketing campaigns

---

## 📊 Key Performance Indicators (KPIs)

1. **Operational Metrics**
   - Booking conversion rate
   - Average booking value
   - Services per booking
   - Cancellation rate
   - On-time performance

2. **Financial Metrics**
   - Monthly recurring revenue (MRR)
   - Average commission per partner
   - Days sales outstanding (DSO)
   - Profit margin by service type

3. **Partner Metrics**
   - Active partners
   - Partner retention rate
   - Average bookings per partner
   - Partner satisfaction score

---

## 🚀 Implementation Roadmap

### Phase 1: Foundation (Months 1-3)
- [ ] Database schema implementation
- [ ] Basic partner portal
- [ ] Service catalog setup
- [ ] Booking system core functionality
- [ ] Payment gateway integration

### Phase 2: Enhancement (Months 4-6)
- [ ] Quotation system
- [ ] Advanced reporting
- [ ] Mobile app development
- [ ] API documentation
- [ ] White-label framework

### Phase 3: Scaling (Months 7-12)
- [ ] Multi-language support
- [ ] Advanced analytics
- [ ] AI-powered recommendations
- [ ] Automated supplier management
- [ ] Global expansion features

---

## 🛠️ Technology Stack

### Frontend
- React 18+ with TypeScript
- Tailwind CSS for styling
- shadcn/ui component library
- React Query for data fetching
- React Router for navigation
- Recharts for analytics visualization

### Backend
- Supabase (PostgreSQL)
- Edge Functions for serverless API
- Row Level Security (RLS)
- Real-time subscriptions
- File storage for documents/images

### Integrations
- Payment: Stripe, PayPal, Payfast
- Communication: SendGrid, Twilio
- Maps: Google Maps API
- Analytics: Google Analytics, Mixpanel
- CRM: HubSpot or Salesforce integration

---

## 📞 Support Infrastructure

### 24/7 Operations Center
- Multi-lingual support team
- Emergency contact protocols
- Real-time issue tracking
- Escalation procedures
- Client feedback system

### Communication Channels
- Phone support: +27 73 237 3200
- Email: info@tpsa.co.za / support@tpsa.co.za
- WhatsApp Business
- Live chat on portal
- Partner Slack/Teams integration

---

## 🎓 Training & Onboarding

### Partner Onboarding Program
1. Welcome kit and contracts
2. Platform training (webinar/in-person)
3. Service catalog familiarization
4. Sample itineraries provided
5. Dedicated account manager assignment
6. Regular product updates

### Staff Training
- DMC operations management
- Customer service excellence
- Product knowledge (destinations, services)
- Safety and emergency procedures
- Cultural sensitivity training

---

## 📈 Growth Strategies

### Service Expansion
- Add new destinations (Mozambique, Namibia, Botswana)
- Luxury safari experiences
- Adventure tourism products
- Wellness and spa retreats
- Golf tourism packages

### Technology Innovation
- AI chatbot for instant quotes
- Virtual reality destination previews
- Blockchain for secure payments
- IoT for vehicle tracking
- Predictive analytics for demand forecasting

---

## 📄 Documentation Requirements

1. **Partner Handbook**
   - Service standards
   - Booking procedures
   - Cancellation policies
   - Emergency protocols

2. **Operations Manual**
   - Standard operating procedures
   - Quality control measures
   - Supplier management
   - Risk management

3. **Marketing Materials**
   - Destination guides
   - Service brochures
   - Rate sheets
   - Sample itineraries
   - High-resolution images

---

## 🎯 Success Metrics

**Year 1 Goals:**
- 50+ Active partner agencies
- 1,000+ Bookings processed
- $2M+ in gross booking value
- 90%+ client satisfaction score
- 95%+ on-time service delivery

**Year 3 Vision:**
- 200+ Global partners
- 10,000+ Annual bookings
- $15M+ gross booking value
- Expansion to 3 additional countries
- Industry leadership position in Southern Africa DMC sector

---

This comprehensive guide provides the foundation for building TPSA into a world-class DMC platform serving global travel professionals.
