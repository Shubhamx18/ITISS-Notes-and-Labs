
# Google & Shodan Dorks: Simple Guide

> Use only on your own systems or in-scope bug bounty targets. Seeing a search result is not permission to log in, try passwords or download data.

## Quick start

1. **Replace `example.com`** with your domain (no `https://`).
2. **Google:** paste a query at https://www.google.com.
3. **Shodan:** sign in at https://www.shodan.io and paste a query. Some filters and larger result sets need a paid account.
4. **Copy from the rendered page**, not the raw file, so no extra characters come with it.

**Suggested order**

1. `hostname:"example.com"` on Shodan to see your servers.
2. `site:example.com -site:www.example.com` on Google to see other subdomains.
3. Exposed files (02), cloud storage (04), then databases on Shodan.
4. Fix or report what you find.

## Part 1: Google queries

### Discovery

| # | Search | Use case |
|---|---|---|
| 01 | `site:example.com -site:www.example.com` | Subdomains other than www |
| 02 | `site:example.com (ext:sql OR ext:db OR ext:log OR ext:bak OR ext:env)` | Database, log, backup and secret files |
| 03 | `site:pastebin.com "example.com"` | Pastes mentioning you |
| 03 | `site:jsfiddle.net "example.com"` | Code snippets mentioning you |
| 03 | `site:codebeautify.org "example.com"` | Code snippets mentioning you |
| 03 | `site:codepen.io "example.com"` | Code snippets mentioning you |

### 04. Cloud storage and shared files

| Search | Use case |
|---|---|
| `site:amazonaws.com "example.com"` | Amazon S3 and other AWS pages |
| `site:blob.core.windows.net "example.com"` | Azure storage |
| `site:dev.azure.com "example.com"` | Azure DevOps projects |
| `site:storage.googleapis.com "example.com"` | Google Cloud Storage |
| `site:digitaloceanspaces.com "example.com"` | DigitalOcean storage |
| `site:firebaseio.com "example.com"` | Firebase databases |
| `site:firebasedatabase.app "example.com"` | Firebase, newer regional address |
| `site:jfrog.io "example.com"` | JFrog repositories |
| `site:drive.google.com "example.com"` | Google Drive files |
| `site:docs.google.com inurl:"/d/" "example.com"` | Shared Google documents |
| `site:sharepoint.com "example.com"` | SharePoint files |
| `(site:onedrive.live.com OR site:1drv.ms) "example.com"` | OneDrive files |
| `(site:dropbox.com/s OR site:dropbox.com/scl) "example.com"` | Dropbox shared links |
| `site:app.box.com/s "example.com"` | Box shared links |

### Inputs to review

These find URLs worth testing. A match is **not** a vulnerability. Google often ignores symbols such as `?` and `=`, so expect some unrelated results.

| # | Search | Check for |
|---|---|---|
| 05 | `site:example.com inurl:".php?id="` | PHP pages that take input |
| 06 | `site:example.com (inurl:q= OR inurl:s= OR inurl:search=)` | XSS (script injection) |
| 07 | `site:example.com (inurl:url= OR inurl:return= OR inurl:next= OR inurl:redir=)` | Open redirect |
| 08 | `site:example.com (inurl:id= OR inurl:pid= OR inurl:cat=)` | SQL injection |
| 09 | `site:example.com (inurl:url= OR inurl:fetch= OR inurl:proxy= OR inurl:path= OR inurl:dest=)` | SSRF (server fetches a link) |
| 10 | `site:example.com (inurl:file= OR inurl:folder= OR inurl:doc=)` | LFI (server reads a file) |
| 11 | `site:example.com (inurl:cmd= OR inurl:exec= OR inurl:run=)` | RCE (server runs a command) |
| 12 | `site:example.com (inurl:email= OR inurl:phone= OR inurl:password= OR inurl:secret=)` | Personal data or secrets in URLs |

### Pages and software

| # | Search | Use case |
|---|---|---|
| 13 | `site:example.com (inurl:config OR inurl:env OR inurl:backup OR inurl:admin)` | Admin, config and backup pages |
| 14 | `site:example.com (inurl:apidocs OR inurl:api-docs OR inurl:swagger)` | API documentation |
| 15 | `site:example.com "choose file"` | Upload forms |
| 16 | `site:example.com inurl:server-status "Apache"` | Exposed Apache status page |
| 17 | `site:example.com (inurl:wp-content OR inurl:wp-admin)` | WordPress |
| 18 | `site:example.com intext:"Powered by Drupal"` | Drupal |
| 19 | `site:example.com (inurl:joomla OR inurl:"option=com_")` | Joomla |

### Reporting

| # | Search | Use case |
|---|---|---|
| 20 | `site:openbugbounty.org inurl:reports intext:"example.com"` | Issues already reported |
| 21 | `"powered by bugcrowd" OR "powered by hackerone" "submit vulnerability report"` | Companies that accept reports |
| 22 | `inurl:"/.well-known/security.txt" "bounty"` | Bounty contact files |

## Part 2: Shodan queries

**For every table after "Start here", add a space and `hostname:"example.com"` to the end.** This keeps results to your domain and its subdomains. Without it, you'll see other people's systems.

Example: `http.title:"Grafana" hostname:"example.com"`

Servers reached only by IP address may have no hostname. If you know your IP ranges, also search with `net:"YOUR.IP.RANGE/24"`.

### Start here (use as written)

| Search | Use case |
|---|---|
| `hostname:"example.com"` | Servers with your domain name |
| `ssl:"example.com"` | Your domain appears in the certificate |
| `ssl.cert.subject.cn:"example.com"` | Certificates issued to that exact name |
| `org:"Your Company Name"` | IP ranges registered to your organization |

`ssl` and `org` can return servers that aren't yours. Confirm ownership before going further.

### Certificates and remote access

| Search | Use case |
|---|---|
| `ssl.cert.expired:true` | Expired certificates |
| `ssl.cert.subject.cn:vpn` | Certificates naming a VPN host |
| `-"AkamaiGHost" -"cloudflare" -"CloudFront"` | Servers possibly not behind a CDN |
| `http.title:"Citrix Gateway"` | Citrix remote access |

### Login pages and admin panels

| Search | Use case |
|---|---|
| `http.title:"login"` | Login pages |
| `http.title:"sign up"` | Registration pages |
| `http.status:302 sso` | Single sign-on redirects |
| `http.status:302 oauth` | OAuth login flows |
| `http.title:"401 Authorization Required"` | Password-protected areas |
| `http.title:"dashboard"` | Dashboards |
| `http.title:"control panel"` | Control panels |
| `http.title:"Login - Adminer"` | Adminer database tool |
| `http.title:"Openfire Admin Console"` | Openfire admin |
| `http.title:"Oracle WebLogic Server Administration Console"` | WebLogic admin |
| `html:"/admin/login/?next=" http.title:"Django"` | Django admin |

### Databases and caches

| Search | Use case |
|---|---|
| `"MongoDB Server Information" port:27017 -authentication` | MongoDB possibly without a password |
| `"Set-Cookie: mongo-express=" "200 OK"` | Mongo Express web panel |
| `port:9200 "elastic indices"` | Elasticsearch |
| `port:11211 product:"Memcached"` | Memcached |
| `port:2379 product:"etcd"` | etcd |

### DevOps, monitoring and logs

| Search | Use case |
|---|---|
| `port:2375 product:"Docker"` | Docker remote control port |
| `product:"Kubernetes" port:10250,2379` | Kubernetes services |
| `"X-Jenkins" http.title:"Dashboard"` | Jenkins build server |
| `http.favicon.hash:81586312` | Jenkins, by icon |
| `http.favicon.hash:1278323681` | GitLab, by icon |
| `"X-Jfrog"` | JFrog |
| `http.title:"SonarQube"` | SonarQube |
| `http.title:"Grafana"` | Grafana |
| `http.title:"Kibana"` | Kibana |
| `http.title:"Prometheus"` | Prometheus |
| `port:9100 http.title:"Node Exporter"` | Server statistics |
| `http.title:"RabbitMQ"` | RabbitMQ |
| `port:8089,8000 "splunkd"` | Splunk |
| `html:"jmx?qry=Hadoop:*"` | Hadoop information |

### Files, leaks and errors

| Search | Use case |
|---|---|
| `http.title:"Index of /"` | Open folder listings |
| `"230 Login successful" port:21` | FTP that accepted a login |
| `"Authentication: disabled" port:445 product:"Samba"` | File shares without a password |
| `"X-Amz-Bucket-Region"` | Amazon S3 responses |
| `http.html:"The wp-config.php creation script uses this file"` | WordPress config text |
| `http.html:"secret_key_base"` | Possible exposed Rails secret |
| `http.title:"phpinfo()"` | PHP settings page |
| `"X-Debug-Token-Link"` | Symfony debug mode |
| `http.title:"DisallowedHost"` | Django debug error page |

### Identify software

| Search | Use case |
|---|---|
| `"Server: Jetty"` | Jetty |
| `"Apache-Coyote/1.1"` | Tomcat |
| `"X-Powered-By" "JBoss"` | JBoss |
| `http.component:"Moodle"` | Moodle (may need a paid plan) |
| `http.favicon.hash:116323821` | Spring Boot, by icon |
| `"NetWeaver"` | SAP NetWeaver |
| `"Confluence"` | Confluence |
| `http.title:"System Dashboard" http.html:"jira"` | Jira |
| `http.title:"Swagger UI"` | API documentation |
| `http.title:"ID_VC_Welcome"` | VMware vCenter |

## When you find something

| Finding | First action |
|---|---|
| Exposed file or secret | Remove public access and **change the secret**. Deleting the file isn't enough. |
| Open database or admin port | Block it with a firewall or VPN, turn on authentication, check logs. |
| Public cloud file or bucket | Turn off public access and review what was shared. |
| Old or unused subdomain | Shut it down and delete its DNS record. |
| Outdated software or debug page | Patch it and turn debug mode off. |
| Page still showing in Google | Fix it first, then request removal in Google Search Console. |
| Someone else's system | Stop. Report it through their security.txt or bounty program. |

**No results doesn't mean you're safe.** It only means nothing matched in that search index.
