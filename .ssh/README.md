# SSH Directory Security

This directory contains sensitive SSH keys and configuration files required for accessing and managing infrastructure nodes. It is crucial to keep the contents of this folder secure and private. Do not share or expose these files publicly.

## Additional Security Measures

In addition to keeping this directory protected, the nodes' firewalls are configured to allow SSH access only from a set of fixed IP addresses belonging to authorized developers. This ensures that even if credentials are compromised, only trusted sources can connect to the nodes.

**Best Practices:**
- Never commit private keys to public repositories.
- Restrict file permissions to prevent unauthorized access.
- Regularly review and update the list of allowed IP addresses.
- Rotate SSH keys periodically.

For any questions or issues regarding SSH access, contact the infrastructure administrator.
