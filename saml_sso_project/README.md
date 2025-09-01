# SAML Single Sign-On (SSO) Demo Project

This project demonstrates a complete SAML 2.0 Single Sign-On implementation using Django with one Identity Provider (IdP) and two Service Providers (SP1, SP2).

## 🎯 Project Overview

The demo showcases:

- **Single Sign-On (SSO)**: Login once, access all applications
- **Single Logout (SLO)**: Logout once, logout from everywhere
- **SAML 2.0 compliance**: Full SAML implementation with metadata exchange
- **Multi-application architecture**: One IdP serving multiple SPs

## 📁 Project Structure

```
saml_sso_project/
├── idp/                 # Identity Provider (Django app)
│   ├── idp/            # Main Django project
│   ├── templates/      # IdP templates
│   ├── certificates/   # SAML signing certificates
│   ├── saml/          # SP metadata files
│   └── attribute_maps/ # SAML attribute mappings
├── sp1/                # Service Provider 1 (Django app)
│   ├── sp1/           # Main Django project
│   ├── templates/     # SP1 templates
│   ├── certificates/ # SAML signing certificates
│   ├── saml/         # IdP metadata files
│   └── attribute_maps/ # SAML attribute mappings
├── sp2/               # Service Provider 2 (Django app)
│   ├── sp2/          # Main Django project
│   ├── templates/    # SP2 templates
│   ├── certificates/ # SAML signing certificates
│   ├── saml/        # IdP metadata files
│   └── attribute_maps/ # SAML attribute mappings
├── requirements.txt   # python3 dependencies
└── README.md         # This file
```

## 🔧 Installation & Setup

### Prerequisites

- python3 3.9+
- xmlsec1 library
- Virtual environment (recommended)

### 1. Install System Dependencies

**Ubuntu/Debian:**

```bash
sudo apt-get update
sudo apt-get install xmlsec1 libxmlsec1-dev libxmlsec1-openssl pkg-config
```

**macOS:**

```bash
brew install xmlsec1
```

**CentOS/RHEL:**

```bash
sudo yum install xmlsec1 xmlsec1-openssl-devel libtool-ltdl-devel
```

### 2. Setup python3 Environment

```bash
# Create and activate virtual environment
python33 -m venv saml_env
source saml_env/bin/activate  # Linux/macOS
# or
saml_env\Scripts\activate  # Windows

# Install python3 dependencies
pip install -r requirements.txt
```

### 3. Generate SAML Certificates

```bash
# Make the script executable and run it
chmod +x generate_certificates.sh
./generate_certificates.sh
```

This creates self-signed certificates for development. **DO NOT use in production!**

### 4. Setup Databases

**Initialize IdP:**

```bash
cd idp
python3 manage.py migrate
python3 manage.py createsuperuser
# Create user: admin / admin123 (for demo)
cd ..
```

**Initialize SP1:**

```bash
cd sp1
python3 manage.py migrate
cd ..
```

**Initialize SP2:**

```bash
cd sp2
python3 manage.py migrate
cd ..
```

## 🚀 Running the Applications

Open **3 separate terminals** and run each application:

**Terminal 1 - Identity Provider:**

```bash
cd idp
python3 manage.py runserver 8000
```

**Terminal 2 - Service Provider 1:**

```bash
cd sp1
python3 manage.py runserver 8001
```

**Terminal 3 - Service Provider 2:**

```bash
cd sp2
python3 manage.py runserver 8002
```

## 🔗 SAML Metadata Exchange

After starting all applications, you need to exchange metadata between IdP and SPs:

### 1. Download Metadata

Open these URLs in your browser and save the XML content:

- **IdP Metadata**: http://localhost:8000/idp/metadata/
- **SP1 Metadata**: http://localhost:8001/saml2/metadata/
- **SP2 Metadata**: http://localhost:8002/saml2/metadata/

### 2. Place Metadata Files

**For IdP (save SP metadata):**

```bash
# Save SP1 metadata
curl http://localhost:8001/saml2/metadata/ > idp/saml/sp1_metadata.xml

# Save SP2 metadata
curl http://localhost:8002/saml2/metadata/ > idp/saml/sp2_metadata.xml
```

**For SP1 (save IdP metadata):**

```bash
curl http://localhost:8000/idp/metadata/ > sp1/saml/idp_metadata.xml
```

**For SP2 (save IdP metadata):**

```bash
curl http://localhost:8000/idp/metadata/ > sp2/saml/idp_metadata.xml
```

### 3. Restart Applications

After placing metadata files, restart all three applications for changes to take effect.

## 🧪 Testing the SSO Flow

### Access Points

- **Identity Provider**: http://localhost:8000
- **Service Provider 1**: http://localhost:8001
- **Service Provider 2**: http://localhost:8002

### Demo Credentials

- **Username**: admin
- **Password**: admin123

### Test Scenarios

**1. Single Sign-On Test:**

1. Visit http://localhost:8001 (SP1)
2. Click "Login via SAML SSO"
3. Login at IdP with admin/admin123
4. You'll be redirected back to SP1, now logged in
5. Open http://localhost:8002 (SP2) in a new tab
6. You should be automatically logged in to SP2!

**2. Single Logout Test:**

1. While logged into both SP1 and SP2, click "Logout (SLO)" on either SP
2. You'll be logged out from both SPs and the IdP
3. Try accessing SP1 or SP2 - you'll need to login again

**3. Cross-Application Access:**

1. Login via SP2 this time
2. Navigate to SP1 - you should be automatically authenticated
3. Check the IdP - you should be logged in there too

## 🔍 Understanding the Architecture

### Identity Provider (IdP)

- **Purpose**: Central authentication server
- **Technology**: Django + djangosaml2idp
- **Responsibilities**:
  - User authentication and management
  - SAML response generation
  - Single Logout coordination
  - Metadata publishing

### Service Providers (SP1, SP2)

- **Purpose**: Applications that delegate authentication to IdP
- **Technology**: Django + djangosaml2
- **Responsibilities**:
  - SAML request generation
  - SAML response consumption
  - User session management
  - Metadata publishing

### SAML Flow

1. **SSO Initiation**: User accesses SP → SP redirects to IdP
2. **Authentication**: User authenticates at IdP
3. **SAML Response**: IdP sends signed SAML assertion to SP
4. **Session Creation**: SP creates local user session
5. **Access Granted**: User accesses SP application

### SLO Flow

1. **Logout Initiation**: User clicks logout on any application
2. **SLO Request**: Application sends logout request to IdP
3. **Session Termination**: IdP terminates its session
4. **Logout Propagation**: IdP sends logout requests to all SPs
5. **Global Logout**: All sessions terminated across all applications

## 🔧 Configuration Details

### Key Settings

**IdP Configuration (idp/idp/settings.py):**

- Uses `djangosaml2idp` for IdP functionality
- Configures SSO and SLO endpoints
- Manages SP metadata and certificates

**SP Configuration (sp1/sp1/settings.py, sp2/sp2/settings.py):**

- Uses `djangosaml2` for SP functionality
- Configures SAML authentication backend
- Handles user creation and attribute mapping

### Ports & URLs

| Application | Port | Base URL              |
| ----------- | ---- | --------------------- |
| IdP         | 8000 | http://localhost:8000 |
| SP1         | 8001 | http://localhost:8001 |
| SP2         | 8002 | http://localhost:8002 |

### Important Endpoints

**IdP Endpoints:**

- Metadata: `/idp/metadata/`
- SSO: `/idp/sso/post/`, `/idp/sso/redirect/`
- SLO: `/idp/slo/post/`, `/idp/slo/redirect/`

**SP Endpoints:**

- Metadata: `/saml2/metadata/`
- ACS: `/saml2/acs/` (Assertion Consumer Service)
- SLS: `/saml2/sls/` (Single Logout Service)
- Login: `/saml2/login/`
- Logout: `/saml2/logout/`

## 🛠️ Troubleshooting

### Common Issues

**1. "xmlsec1 not found" Error:**

```bash
# Install xmlsec1 (see system dependencies above)
# Verify installation:
which xmlsec1
```

**2. Metadata Not Found Errors:**

- Ensure metadata files are correctly placed in `saml/` directories
- Restart applications after adding metadata
- Check file permissions

**3. Certificate Errors:**

- Regenerate certificates: `./generate_certificates.sh`
- Ensure certificate files exist in `certificates/` directories

**4. SAML Authentication Failures:**

- Check Django logs for detailed error messages
- Verify metadata exchange is complete
- Ensure all applications are running

**5. Cross-Origin Issues:**

- All applications must be accessible via the configured URLs
- Use localhost (not 127.0.0.1) consistently

### Debug Tips

**Enable Debug Logging:**
Add to settings.py:

```python3
LOGGING = {
    'version': 1,
    'disable_existing_loggers': False,
    'handlers': {
        'console': {
            'class': 'logging.StreamHandler',
        },
    },
    'loggers': {
        'djangosaml2': {
            'handlers': ['console'],
            'level': 'DEBUG',
        },
        'djangosaml2idp': {
            'handlers': ['console'],
            'level': 'DEBUG',
        },
    },
}
```

**Check SAML Messages:**

- Browser Developer Tools → Network tab
- Look for SAML POST requests
- Inspect SAML Request/Response XML

## 🔐 Security Notes

⚠️ **This is a development/demo setup only!**

**For Production:**

- Replace self-signed certificates with CA-signed certificates
- Use HTTPS for all endpoints
- Implement proper secret key management
- Configure secure session settings
- Enable CSRF protection
- Implement proper logging and monitoring
- Use production-grade databases
- Follow SAML security best practices

## 📚 Additional Resources

- [SAML 2.0 Specification](http://docs.oasis-open.org/security/saml/v2.0/)
- [djangosaml2 Documentation](https://djangosaml2.readthedocs.io/)
- [djangosaml2idp Documentation](https://djangosaml2idp.readthedocs.io/)
- [pysaml2 Documentation](https://pysaml2.readthedocs.io/)

## 🤝 Contributing

This is a demo project for educational purposes. Feel free to:

- Report issues
- Suggest improvements
- Create pull requests
- Use as a learning resource

## 📄 License

This project is provided for educational and demonstration purposes. Use at your own risk and ensure proper security measures for any production use.

---

**Happy SAML SSO Testing! 🎉**
