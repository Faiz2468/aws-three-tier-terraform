package main

import rego.v1

# Only ports 80 and 443 may be open to the internet
deny contains msg if {
	some r in input.resource_changes
	r.type == "aws_security_group"
	some rule in r.change.after.ingress
	"0.0.0.0/0" in rule.cidr_blocks
	not rule.from_port in {80, 443}
	msg := sprintf("%s opens port %d to the internet (only 80 and 443 are allowed)", [r.address, rule.from_port])
}

# Databases must never be public
deny contains msg if {
	some r in input.resource_changes
	r.type == "aws_db_instance"
	r.change.after.publicly_accessible == true
	msg := sprintf("%s must not be publicly accessible", [r.address])
}

# Database storage must be encrypted
deny contains msg if {
	some r in input.resource_changes
	r.type == "aws_db_instance"
	not r.change.after.storage_encrypted
	msg := sprintf("%s must have storage encryption enabled", [r.address])
}

# Instances must require IMDSv2
deny contains msg if {
	some r in input.resource_changes
	r.type == "aws_launch_template"
	not r.change.after.metadata_options[0].http_tokens == "required"
	msg := sprintf("%s must require IMDSv2 (http_tokens = required)", [r.address])
}