# CampusLearn - Complete Learning Management System

A comprehensive, microservices-based Learning Management System (LMS) built with React, Node.js, and SQL Server. CampusLearn provides a complete platform for educational institutions to manage courses, students, assignments, and learning resources.

## 🚀 Features

### 🎓 Student Portal
- **Course Enrollment**: Browse and enroll in available courses
- **Interactive Dashboard**: View enrolled courses, assignments, and grades
- **Assignment Submission**: Upload assignments in various formats
- **Progress Tracking**: Monitor course progress and performance
- **Discussion Forums**: Engage with peers and instructors
- **Calendar Integration**: View deadlines and important dates

### 👨‍🏫 Lecturer Portal
- **Course Management**: Create and manage courses with detailed syllabi
- **Content Creation**: Upload learning materials and resources
- **Assignment Creation**: Design assignments with flexible submission options
- **Quiz Management**: Create automated quizzes with various question types
- **Student Management**: Track student progress and grade assignments
- **Analytics**: View course statistics and student performance

### 🛡️ Admin Portal
- **User Management**: Manage students, lecturers, and admin accounts
- **System Monitoring**: Track system health and performance metrics
- **Course Administration**: Oversee all courses and departments
- **Reporting**: Generate comprehensive reports and analytics
- **Security Management**: Manage permissions and access controls
- **System Configuration**: Customize platform settings and features

## 🏗️ Architecture

### Microservices Architecture
CampusLearn is built using a microservices architecture for scalability, maintainability, and independent deployment:

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Frontend      │    │   API Gateway   │    │   Load Balancer │
│   (React)       │◄──►│   (Nginx)       │◄──►│   (Nginx)       │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                │
                                ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│  Auth Service   │    │ Course Service  │    │   Database      │
│   (Node.js)     │    │   (Node.js)     │    │   (SQL Server)  │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

### Technology Stack

#### Frontend
- **React 18** with Hooks and Context API
- **Tailwind CSS** for modern, responsive styling
- **Axios** for API communication
- **React Router** for navigation
- **Chart.js** for data visualization

#### Backend Services
- **Node.js** with Express.js
- **JWT** for authentication
- **bcryptjs** for password hashing
- **SQL Server** with mssql driver
- **Joi** for input validation
- **Helmet** for security headers
- **Rate limiting** for API protection

#### Database
- **Microsoft SQL Server 2022**
- **Stored Procedures** for complex operations
- **Indexes** for performance optimization
- **Foreign Key Constraints** for data integrity
- **Transactions** for data consistency

#### Deployment
- **Docker** for containerization
- **Kubernetes** for orchestration
- **Nginx** for reverse proxy and load balancing
- **Docker Compose** for local development

## 📊 Database Schema

### Core Tables
- **Users**: Student, Lecturer, and Admin accounts
- **Courses**: Course information and metadata
- **Topics**: Course content, lessons, assignments, and quizzes
- **Enrollments**: Student course enrollments and grades

### Sample Data
The platform includes comprehensive sample data:
- **10 Computer Science Courses** with detailed descriptions
- **15 Sample Users** (1 Admin, 4 Lecturers, 10 Students)
- **45+ Course Enrollments** with attendance tracking
- **40+ Topics** including lessons, assignments, and quizzes

## 🚀 Quick Start

### Prerequisites
- **Node.js** 18+ 
- **Docker** and Docker Compose
- **SQL Server** 2022+ (or use Docker image)
- **Git** for version control

### Option 1: Docker Compose (Recommended)

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd campuslearn
   ```

2. **Start the platform**
   ```bash
   docker-compose up -d
   ```

3. **Initialize the database**
   ```bash
   # Copy SQL scripts to database container
   docker cp database/scripts campuslearn-db:/scripts/
   
   # Execute scripts
   docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "YourStrongPassword123!" -i "/scripts/01-complete-schema.sql"
   docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "YourStrongPassword123!" -i "/scripts/02-courses-data.sql"
   docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "YourStrongPassword123!" -i "/scripts/03-enrollments-data.sql"
   docker exec campuslearn-db /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "YourStrongPassword123!" -i "/scripts/04-topics-data.sql"
   ```

4. **Access the application**
   - Frontend: http://localhost:3000
   - API Health: http://localhost:80/health

### Option 2: Local Development

1. **Database Setup**
   - Install SQL Server 2022
   - Create `CampusLearnDB` database
   - Execute SQL scripts in `database/scripts/` folder

2. **Backend Services**
   ```bash
   # Auth Service
   cd backend/auth-service
   npm install
   cp .env.example .env
   # Update .env with your database credentials
   npm run dev

   # Course Service
   cd ../course-service
   npm install
   cp .env.example .env
   # Update .env with your database credentials
   npm run dev
   ```

3. **Frontend Application**
   ```bash
   cd frontend/campuslearn-app
   npm install
   npm start
   ```

## 🔐 Default Login Credentials

### Admin Account
- **Email**: admin@campuslearn.com
- **Password**: password
- **Role**: Admin

### Lecturer Accounts
- **Email**: dr.smith@campuslearn.com
- **Password**: password
- **Role**: Lecturer

- **Email**: dr.johnson@campuslearn.com
- **Password**: password
- **Role**: Lecturer

### Student Accounts
- **Email**: alice.wong@campuslearn.com
- **Password**: password
- **Role**: Student

- **Email**: bob.chen@campuslearn.com
- **Password**: password
- **Role**: Student

## 📚 Available Courses

The platform includes 10 Computer Science courses:

1. **CS101 - Introduction to Programming** (Python)
2. **CS201 - Data Structures and Algorithms**
3. **CS202 - Web Development** (React & Node.js)
4. **CS301 - Database Systems** (SQL Server)
5. **CS401 - Artificial Intelligence**
6. **CS302 - Cybersecurity Fundamentals**
7. **CS303 - Software Engineering**
8. **CS402 - Machine Learning**
9. **CS304 - Computer Networks**
10. **CS305 - Operating Systems**

## 🛠️ Development

### Project Structure
```
campuslearn/
├── backend/
│   ├── auth-service/          # Authentication service
│   ├── course-service/        # Course management service
│   ├── assessment-service/    # Assignment & quiz service
│   ├── media-service/         # File upload service
│   ├── discussion-service/    # Forum & discussion service
│   ├── subscription-service/  # Course enrollment service
│   └── feedback-service/      # Grades & feedback service
├── frontend/
│   └── campuslearn-app/       # React frontend application
├── database/
│   └── scripts/               # SQL schema and data scripts
├── deployment/
│   ├── docker/               # Docker configuration
│   ├── kubernetes/           # Kubernetes manifests
│   └── nginx/               # Nginx configuration
└── docs/                    # Documentation
```

### API Endpoints

#### Authentication Service
- `POST /api/auth/login` - User login
- `POST /api/auth/register` - User registration
- `GET /api/auth/profile` - Get user profile

#### Course Service
- `GET /api/courses` - Get all courses
- `GET /api/courses/:id` - Get course by ID
- `POST /api/courses` - Create new course (Lecturer/Admin)
- `PUT /api/courses/:id` - Update course (Lecturer/Admin)
- `DELETE /api/courses/:id` - Delete course (Lecturer/Admin)
- `GET /api/courses/lecturer/:lecturerId` - Get courses by lecturer

### Environment Variables

#### Backend Services
```env
PORT=3001
NODE_ENV=development
DB_SERVER=localhost
DB_USER=sa
DB_PASSWORD=YourPassword123
DB_DATABASE=CampusLearnDB
JWT_SECRET=your-super-secret-jwt-key
JWT_EXPIRES_IN=24h
CORS_ORIGIN=http://localhost:3000
```

## 🚀 Deployment

### Docker Deployment
```bash
# Build and start all services
docker-compose up -d --build

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

### Kubernetes Deployment
```bash
# Create namespace
kubectl create namespace campuslearn

# Apply all configurations
kubectl apply -f deployment/kubernetes/

# Check deployment status
kubectl get pods -n campuslearn
kubectl get services -n campuslearn
```

## 🔧 Configuration

### Database Configuration
Update the connection strings in each service's `.env` file:
```env
DB_SERVER=your-db-server
DB_USER=your-db-user
DB_PASSWORD=your-db-password
DB_DATABASE=CampusLearnDB
```

### JWT Configuration
Update JWT secrets in production:
```env
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
JWT_EXPIRES_IN=24h
```

## 📈 Monitoring and Logging

### Health Checks
- **Frontend**: `GET /health`
- **Auth Service**: `GET /health`
- **Course Service**: `GET /health`
- **Database**: SQL connection health check

### Logging
- Application logs are sent to console and can be configured for file output
- Database queries are logged for debugging
- API requests are logged with response times

## 🔒 Security Features

### Authentication & Authorization
- JWT-based authentication
- Role-based access control (Student, Lecturer, Admin)
- Password hashing with bcryptjs
- Token expiration and refresh

### API Security
- Rate limiting on authentication endpoints
- Input validation with Joi
- CORS configuration
- Security headers with Helmet
- SQL injection prevention

### Data Protection
- Encrypted password storage
- Secure session management
- Input sanitization
- HTTPS enforcement in production

## 🧪 Testing

### Running Tests
```bash
# Backend tests
cd backend/auth-service
npm test

# Frontend tests
cd frontend/campuslearn-app
npm test
```

### Test Coverage
- Unit tests for all services
- Integration tests for API endpoints
- E2E tests for user workflows
- Database migration tests

## 📚 Documentation

- [API Documentation](docs/api.md)
- [Database Schema](docs/database.md)
- [Deployment Guide](docs/deployment.md)
- [Development Guide](docs/development.md)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙋‍♂️ Support

For support and questions:
- Create an issue on GitHub
- Check the documentation
- Contact the development team

## 🗺️ Roadmap

### Phase 1 (Completed)
- [x] Basic authentication system
- [x] Course management
- [x] User dashboards
- [x] Database schema
- [x] Docker deployment

### Phase 2 (In Progress)
- [ ] Assignment management system
- [ ] Quiz and assessment system
- [ ] File upload functionality
- [ ] Discussion forums
- [ ] Email notifications

### Phase 3 (Future)
- [ ] Mobile app development
- [ ] Real-time collaboration
- [ ] Advanced analytics
- [ ] Video streaming
- [ ] Integration with external tools

---

Built with ❤️ by the CampusLearn Team