# Terraform & Docker: Secure Web Application (Option 1)

Two Terraform-managed Docker containers on one custom network:
- **web**: Nginx reverse proxy; bind-mounted config; host listener `127.0.0.1:8080` only.
- **app**: Flask application with `/` and `/health`; port 5000 is private to the Docker network.

This goes beyond the one-container lecture example by adding a private backend, reverse proxy,
custom shared network, health endpoint, and automated HTTP/DNS verification.

## Requirements
Windows 11, Docker Desktop (Linux engine running), Terraform, Git, PowerShell.

## Deploy (run in this folder in Windows PowerShell)
```powershell
docker version
docker ps
terraform version

docker build -t secure-web-flask:1.0 ./flask
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```
Answer `yes` at the Terraform approval prompt.

Visit <http://127.0.0.1:8080/> and <http://127.0.0.1:8080/health>.

## Verify service communication and bind mount
```powershell
docker ps
docker network inspect secure_web_network
docker inspect web --format '{{json .Mounts}}'
docker exec web wget -qO- http://app:5000/health
Invoke-RestMethod http://127.0.0.1:8080/health
powershell -ExecutionPolicy Bypass -File ./tests/verify.ps1
terraform plan
```
The second `terraform plan` should report **No changes**.

Capture screenshots of successful commands and the browser response **before** destruction.

## Git and GitHub
Create a new empty GitHub repository. At least two meaningful commits are required.
For example, after completing the base deployment, commit the initial files; then improve
and test the health endpoint, making a second commit and applying/testing again. Commit only
real work you have made. The `.gitignore` excludes local Terraform state and credentials.
Keep `.terraform.lock.hcl` tracked when it is generated.

## Cleanup
```powershell
terraform destroy
```
Answer `yes`. Capture the successful destroy output. Destroy only after collecting screenshots.

## Troubleshooting
If the Docker provider cannot reach the daemon, ensure Docker Desktop Linux engine is running,
then check `docker context ls` and run `docker ps` again. The Terraform provider is configured
for the documented Windows named pipe `npipe:////.//pipe//docker_engine`.
If image build fails with a containerd-specific provider error, check Docker Desktop's image
store settings and the provider documentation before changing settings.
If you see a name conflict for `app` or `web`, inspect the pre-existing container; do not delete
unrelated containers. This starter has not been executed against your personal Docker engine.
