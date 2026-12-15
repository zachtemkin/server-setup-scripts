# Server Setup Scripts

## [host-manager.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/host-manager.sh)
#### An interactive TUI for managing your server instances.
This script provides a menu-driven interface to run the other setup, removal, and maintenance scripts on a remote server via SSH.
- Create new React, Vite, or Express instances.
- Remove existing React or Express instances.
- Rebuild/reload existing React, Vite, or Express instances.
- View git remote URLs for all instances.

## Running a setup script without prompts
The three setup scripts accept `--name`, `--id` and `--domain`. Passing `--name` answers every question, so the script can run unattended, for example over SSH:

```
ssh user@server '~/scripts/setup-new-vite-app.sh --name "My App"'
```

The ID defaults to the name in lowercase with hyphens, and the URL to `<id>.<domain>`. Without flags the scripts ask the same questions as before. A setup script stops before creating anything if the app directory or the domain's Apache config already exists.

None of the scripts ask for a sudo password when sudo works without one.

## [setup-new-domain.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/setup-new-domain.sh)
#### Setup an Apache VirtualHost for a domain or subdomain serving PHP or HTML

This script is not included in this repository.
1. Create root directory for domain
2. Create public html directory
3. Change permissions for domain directory to specified user
4. If an index.html file doesn't exist, create a placeholder one
5. Optional: Pick PHP version
6. Create a VirtualHost config file that points to the domain directory
7. Reload Apache
8. If Git, set up a hook that deploys any commits made to this repo 
9. Optional: Set up a bare Git repository in the domain directory

## [setup-new-express-server.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/setup-new-express-server.sh)
#### Setup an Express server accessible from a Apache VirtualHost subdomain

1. Find an available port
2. Create root directory for domain
3. Change permissions for domain directory to specified user
4. Create a basic server
5. Create a basic README.md
6. Create basic package.json file
7. Install node modules
8. Start node process
9. Create a VirtualHost config file that proxies requests to node
10. Enable site in Apache
11. Reload Apache
12. Initialize Git repository
13. Create basic gitignore file
14. Commit basic code
15. Set up a hook that deploys any commits made to this repo

## [restart-express-server.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/restart-express-server.sh)
#### Restart an Express server created by [setup-new-express-server.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/setup-new-express-server.sh)

1. Stop node process
2. Install node modules
3. Start node process
4. Reload Apache

## [remove-express-server.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/remove-express-server.sh)
#### Decommission an Express server created by [setup-new-express-server.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/setup-new-express-server.sh)

1. Disable site in Apache
2. Delete Apache config file
3. Delete site directory
4. Stop node process
5. Reload Apache

## [setup-new-react-app.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/setup-new-react-app.sh)
#### Setup a Create React App accessible from an Apache VirtualHost domain or subdomain

1. Create root directory for app
2. Create src directory for app
3. Create public directory for app
4. Creates basic files in src/
5. Creates basic files in public/
6. Create a basic README.md
7. Create a basic package.json
8. Create a setup-log.json
9. Change permissions for app directory to specified user
10. Install node modules
11. Build app for production
12. Create a VirtualHost config file that points to the app's build directory
13. Enable site in Apache
14. Reload Apache
15. Initialize Git repository
16. Create basic gitignore file
17. Commit basic code
18. Set up a hook that deploys any commits made to this repo 

## [rebuild-react-app.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/rebuild-react-app.sh)
#### Rebuild a React app created by [setup-new-react-app.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/setup-new-react-app.sh)

1. Install node modules
2. Build app for production
3. Reload Apache
   
## [remove-react-app.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/remove-react-app.sh)
#### Decommission a React app created by [setup-new-react-app.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/setup-new-react-app.sh)

1. Disable site in Apache
2. Delete Apache config file
3. Delete app directory
4. Reload Apache

## [setup-new-vite-app.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/setup-new-vite-app.sh)
#### Setup a Vite (React) app accessible from an Apache VirtualHost domain or subdomain

1. Create root directory for app
2. Create src and public directories
3. Creates basic files in src/ and public/
4. Create a basic README.md
5. Create a basic package.json and other config files (vite.config.js, .eslintrc.cjs)
6. Create a setup-log.json
7. Change permissions for app directory to specified user
8. Install node modules
9. Build app for production
10. Create a VirtualHost config file that points to the app's dist directory
11. Enable site in Apache
12. Reload Apache
13. Initialize Git repository
14. Create basic gitignore file
15. Commit basic code
16. Set up a hook that deploys any commits made to this repo 

## [rebuild-vite-app.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/rebuild-vite-app.sh)
#### Rebuild a Vite app created by [setup-new-vite-app.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/setup-new-vite-app.sh)

1. Install node modules
2. Build app for production
3. Reload Apache
   
## [remove-vite-app.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/remove-vite-app.sh)
#### Decommission a Vite app created by [setup-new-vite-app.sh](https://github.com/fcc-lol/server-setup-scripts/blob/main/setup-new-vite-app.sh)

1. Disable site in Apache
2. Delete Apache config file
3. Delete app directory
4. Reload Apache
