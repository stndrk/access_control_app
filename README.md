# 🚀 Application Setup Guide

Follow the steps below to set up the application on your local machine.

---

## 📋 Prerequisites

- **Ruby**: 3.2.2  
- **Rails**: 8.0.1  
- **Bundler**: 2.5.21

---

## ⚙️ Setup Instructions

```bash
# Install Ruby and set local version
rbenv install 3.2.2
rbenv local 3.2.2

# Install Rails
gem install rails -v 8.0.1

# Clone the repository and navigate to the project directory
git clone <repo-name> && cd <repo-name>

# Install the specified Bundler version
gem install bundler -v 2.5.21

# Install project dependencies
bundle install

# Set up the database
rails db:create && rails db:migrate && rails db:seed

# Add and install Tailwind CSS
bundle add tailwindcss-rails && rails tailwindcss:install

# Start the Rails server
rails s

# Open your browser and go to:
http://localhost:3000/users/new