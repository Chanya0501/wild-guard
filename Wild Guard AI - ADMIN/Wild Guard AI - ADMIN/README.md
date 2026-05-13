# Wild Guard Admin Dashboard

A comprehensive React TypeScript admin panel for managing Wild Guard wildlife protection operations. Built with Vite, Tailwind CSS, and shadcn UI components for a modern, responsive interface.

## 🎯 Project Overview

The Wild Guard Admin Dashboard provides administrators and supervisors with:
- Real-time monitoring of field officers and incidents
- Device management and configuration
- User authentication and role-based access control
- Analytics and reporting on protection activities
- Alert management and incident tracking
- Map visualization of protected areas and incidents

## 🛠️ Technology Stack

- **Framework**: React 18+ with TypeScript
- **Build Tool**: Vite (lightning-fast development)
- **Styling**: Tailwind CSS + PostCSS
- **UI Components**: shadcn UI (Radix UI + Tailwind)
- **Form Handling**: React Hook Form + Zod validation
- **Backend**: Supabase (PostgreSQL, Auth, Real-time)
- **Testing**: Vitest + React Testing Library
- **Linting**: ESLint with TypeScript support

## 📁 Project Structure

```
Wild Guard AI - ADMIN/
├── index.html                 # HTML entry point
├── package.json              # Dependencies and scripts
├── vite.config.ts            # Vite configuration
├── vitest.config.ts          # Test runner configuration
├── tsconfig.json             # TypeScript configuration
├── tailwind.config.ts        # Tailwind CSS configuration
├── postcss.config.js         # PostCSS plugins
├── eslint.config.js          # ESLint rules
│
├── src/
│   ├── main.tsx              # React entry point
│   ├── App.tsx               # Root component
│   ├── index.css             # Global styles
│   │
│   ├── components/           # Reusable UI components
│   │   ├── ui/               # shadcn UI components
│   │   ├── layout/           # Layout components
│   │   ├── dashboard/        # Dashboard specific components
│   │   └── common/           # Common components
│   │
│   ├── pages/                # Page components (routes)
│   ├── services/             # API and business logic
│   ├── hooks/                # Custom React hooks
│   ├── context/              # React context for state
│   ├── types/                # TypeScript type definitions
│   ├── utils/                # Utility functions
│   ├── styles/               # CSS and theme styles
│   └── __tests__/            # Test files
│
├── public/                   # Static assets
├── dist/                     # Build output (generated)
├── node_modules/             # Dependencies (gitignored)
│
├── .env                      # Local environment variables (gitignored)
├── .env.example              # Environment variable template
├── .gitignore                # Git ignore rules
├── components.json           # shadcn UI components config
└── scripts/                  # Utility scripts
```

## 🚀 Getting Started

### Prerequisites

- Node.js 18+ and npm/yarn
- Supabase account with configured database
- Git

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd "Wild Guard AI - ADMIN"
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Configure environment variables**
   ```bash
   cp .env.example .env
   ```
   
   Edit `.env`:
   ```env
   VITE_SUPABASE_URL=https://your-project.supabase.co
   VITE_SUPABASE_ANON_KEY=your-anon-key
   VITE_API_URL=http://localhost:3000
   ```

4. **Start development server**
   ```bash
   npm run dev
   ```
   
   Access at `http://localhost:5173`

## 📝 Available Scripts

```bash
# Development
npm run dev              # Start Vite dev server with HMR
npm run build           # Build for production

# Testing
npm test                # Run tests once
npm run test:watch     # Run tests in watch mode

# Code Quality
npm run lint            # Check ESLint violations
npm run lint:fix       # Fix ESLint violations

# Admin Tasks
npm run create-admin    # Create initial admin user
npm run seed-devices    # Seed test IoT devices
```

## 🔐 Authentication

### Login Flow

1. User enters email/password
2. Supabase validates credentials via PKCE flow
3. JWT token stored in secure HttpOnly cookie
4. User redirected to dashboard
5. Protected routes verify authentication

### Roles & Permissions

- **Admin** - Full system access, user management
- **Supervisor** - Officer management, incident approval
- **Viewer** - Read-only access to dashboards

## 📊 Dashboard Features

### Overview Section
- Total incidents this month
- Active officers in field
- Devices online
- Alerts pending

### Incidents Management
- View all incidents with filters
- Create/edit incident reports
- Attachment uploads
- Incident history and timeline

### Officer Management
- View officer profiles and status
- Track location in real-time
- Assign/reassign officers
- Manage officer credentials

### Devices Management
- Monitor IoT sensor devices
- Configure device settings
- View sensor data streams
- Battery and signal strength

### Analytics & Reports
- Incident trends over time
- Officer performance metrics
- Most active areas
- Export reports (PDF, CSV)

## 🎨 Styling

### Tailwind CSS Configuration

Customized theme in `tailwind.config.ts` with:
- Brand colors (primary, secondary)
- Custom spacing scale
- Extended typography
- Dark mode support

## 🧪 Testing

```bash
npm run test:watch
```

Test shadcn components with proper accessibility standards.

## 🚀 Production Deployment

### Build for Production

```bash
npm run build
```

Creates optimized `dist/` folder.

### Deployment Options

1. **Vercel** (Recommended)
   ```bash
   npm install -g vercel
   vercel
   ```

2. **Netlify**
   ```bash
   npm run build
   # Deploy dist/ folder via Netlify UI
   ```

## 🔐 Environment Variables

| Variable | Description |
|----------|-------------|
| `VITE_SUPABASE_URL` | Supabase project URL |
| `VITE_SUPABASE_ANON_KEY` | Supabase anonymous key |
| `VITE_API_URL` | Backend API base URL |
| `VITE_APP_NAME` | Application name |

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| Build fails | Clear `node_modules`, run `npm install` |
| Vite port in use | Change port: `npm run dev -- --port 3000` |
| Supabase connection fails | Verify URL/key in `.env`, check network |

## 🤝 Contributing

1. Create a feature branch: `git checkout -b feature/your-feature`
2. Make changes and test locally
3. Run linter: `npm run lint:fix`
4. Commit with clear messages
5. Push and open a pull request

## 📄 License

[Add your license here]

## 👨‍💻 Author

[Your Name/Organization]

## 🆘 Support

For issues or questions:
1. Check existing GitHub issues
2. Contact [your-email@example.com]

## 🔗 Related Projects

- [Wild Guard Mobile App](../chanya%20app) - Mobile application
- [GModel](../GModel) - Gunshot detection ML model
- [GSDS](../GSDS_NEW) - IoT sensor system
- Edit files directly within the Codespace and commit and push your changes once you're done.

## What technologies are used for this project?

This project is built with:

- Vite
- TypeScript
- React
- shadcn-ui
- Tailwind CSS

## How can I deploy this project?

Simply open [Lovable](https://lovable.dev/projects/REPLACE_WITH_PROJECT_ID) and click on Share -> Publish.

## Can I connect a custom domain to my Lovable project?

Yes, you can!

To connect a domain, navigate to Project > Settings > Domains and click Connect Domain.

Read more here: [Setting up a custom domain](https://docs.lovable.dev/features/custom-domain#custom-domain)
