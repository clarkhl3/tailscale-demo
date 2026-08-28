# Overview
This project is meant to serve as a demonstration of the TailScale platform. For the scenario, a business has an API server that sits in AWS and needs to be accessed by a set of mobile workers using an
application that makes API calls. This API server will then update a web interface, which is also segmented off. From there, management will be able to access the web page to see what the latest POST was. 
This scenario is from a real-world customer engagement where they set out to solve for this (almost) exact problem.

## Why?
I chose this use case because of the "real-world" aspect. A customer had this exact scenario and we have been working to help them solve it another way, but it seemed like a perfect scenario for TailScale.

## Architecture Overview
This project is comprised of four devices. Two of the devices are spun up in AWS using Terraform. The other two devices are an iPhone and a laptop. The mobile device is allowed to communicate to the API 
server over port 443, but cannot access the management portal. The API server is then able to communicate to the web server, but only over port 8080. Lastly, the management devices (the laptop) are able to 
access the "management" interface to see the latest API update.

### Diagram:
```mermaid
flowchart LR
    subgraph clients["Client devices"]
        phone["Mobile Device<br/>tag:Mobile-Workers<br/>Shortcuts app"]
        mac["Laptop<br/>tag:Management"]
    end

    subgraph aws["AWS · VPC 10.60.0.0/16 · us-east-1a"]
        subgraph sg["Security group: zero ingress rules"]
            subgraph apinode["tf-api-server · tag:API-Server"]
                apiserve["tailscale serve<br/>:443"]
                apiapp["uvicorn<br/>:8000"]
            end
            subgraph webnode["tf-web-server · tag:Web-Server"]
                webserve["tailscale serve<br/>:443 · TLS termination"]
                webapp["uvicorn<br/>:8080<br/>read + publish"]
            end
        end
    end

    phone ==>|"443 · POST /publish"| apiserve
    apiserve --> apiapp
    apiapp ==>|"8080 · POST /publish<br/>east-west hop"| webapp
    mac -->|"443 · GET /"| webserve
    webserve --> webapp

    phone x--x|"8080 · DENIED by policy"| webapp

    classDef gap stroke:#c00,stroke-width:2px,stroke-dasharray:4
    classDef denied stroke:#888,stroke-dasharray:2
    class webapp default
```


## Setup and deployment instructions
### Requirements
Tools:
- Terraform
- AWS CLI configured and working
- TailScale CLI
  
AWS:
- Credentials and permission to create VPC, subnet, internet gateway, route table, security group, and EC2 instances
- This scenario uses us-east-1. This is hard coded in network.tf
- t4g.micro availability in the region.
  
TailScale:
- MagicDNS enabled
- HTTPS certificates enabled
- Server enabled
- Tags declared in tagOwners
- This project uses four tags: API-Server, Web-Server, Management, and Mobile-Workers
- A trust credential with permission to write on Auth Keys with the API-Server and Web-Server tags selected. Also needs write on Policy File.

Devices:
- a management device tagged with the management tag
- a mobile device tagged with Mobile-Workers

### Setup
1. Clone the repository using _Git clone https://github.com/clarkhl3/tailscale-demo.git_
2. Prepare the Tailnet - Enable MagicDNS, HTTPS Certificates, and Server. Then, grab the Access Controls from the policy.hujson file and add it to your configuration.
3. Deploy TailScale to your laptop and mobile device. Then tag you management and mobile device
4. Create the OAuth trust credential
5. edit the terraform.tfvars.example file and convert it to terraform.tfvars. Then run the commands mentioned, passing your client ID and secret.
6. Run terraform init, terraform plan, terraform apply

### How to validate it works
After ~3-5 minutes, log into the TailScale portal. You should see the two servers that were created in AWS (tf-api-server and tf-web-server). From the management device, you should be able to open up a browser
and navigate to https://tf-web-server.<yourtailnet>/
<img width="850" height="282" alt="image" src="https://github.com/user-attachments/assets/6cf15eb0-bfa7-4224-91c9-129e98c75b43" />

Then, from a mobile device, you should be able to POST to the API-Server over 443. I used iOS shortcuts to make the POST:
<img width="373" height="786" alt="image" src="https://github.com/user-attachments/assets/78119e78-b0c8-4a07-8409-6d684eccb535" />

After refreshing the webpage, you should then see the updated API POST:
<img width="812" height="260" alt="image" src="https://github.com/user-attachments/assets/7ac8c045-dfe3-4501-aaa1-d106645c0511" />

If you attempt to reach the web server directly from the mobile device, you should receive an error:
<img width="383" height="795" alt="image" src="https://github.com/user-attachments/assets/e20d2c67-59bf-4b29-9516-9559bbddd2a8" />


## Assumptions
This project assumes basic knowledge of AWS, TailScale, and API calls.

## What worked well
TailScale. The easiest part of this entire project was setting up the initial configuration manually. I was able to get a working demo within ~1-2 hours including spinning up the AWS servers and getting
the API and Web services running. The TailScale platform was very intuitive.

## What was difficult or suprising
The most difficult aspect of this was working on the automation. I had never used Terraform (or git) before starting this project, so learning about the platform took the longest amount of time. Even after
getting the automations going, the main challenge was getting the API and web services to spin up properly each time I rebuilt them. In a project about TailScale, the most challenging pieces had nothing to 
do with TailScale...

## What I would do differently with more time
If I had more time, there are definitely some improvements that could be made around what the web interface looks like. This could definitely be fleshed out more to create a better looking demonstration of
the platform. I also would work to get the actual user who made the API post to show up instead of the default setting. I did not have a lot of time to work on this project due to work travel, but I am certain there are other TailScale features that I could have leveraged to make this more secure (such as more restrictive RBAC). There is also a slight gap that I would fix where the laptops can technically POST as well, but that isn't very clear. To fix this, I would either separate out the process that is both listening for the API post and serving the webpage or I would work around the loopback address to say that if it originates from the loopback, it isn't allowed to publish (server proxied requests, from my understanding, originate from 127.0.0.1).

## AI Assistance
Due to my lack of time caused by work travel (and because AI is great at making something quickly like an example API service and web server), I leverage AI for the creation of the python scripts. Aside from this,
AI was mainly leveraged as a soundboard and "teacher" as I was working through technology that I had not used before. AI, when given the right sources, has shown to be great at helping me understand technologies 
and how to get them working in a reasonably straightforward fashion. Because of this, and because Visual Studio basically fills in your code for you, many of the terraform files also contain excerpts from my
back and forth with Claude/Copilot.

