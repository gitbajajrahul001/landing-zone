
# **NorthStar Financial Group**

# **Azure Multi-Region Hybrid Network Architecture**

## **High-Level Design (HLD)**

Document version: 1.0 | Status: Architecture baseline | Classification: Technical reference / learning case study

# **1. Document Control**

| Attribute                     | Value                                              |
| ----------------------------- | -------------------------------------------------- |
| Customer                      | NorthStar Financial Group (Fictional)              |
| Industry                      | Banking, Financial Services and Insurance (BFSI)   |
| Document                      | Azure Multi-Region Hybrid Network HLD              |
| Version                       | 1.0                                                |
| Architecture scope            | Network and connectivity                           |
| Azure regions                 | US and Europe                                      |
| Connectivity model            | Hybrid, multi-region, hub-and-spoke                |
| Primary hybrid connectivity   | Azure ExpressRoute                                 |
| Secondary hybrid connectivity | Site-to-Site VPN                                   |
| Network security              | Palo Alto Networks Next-Generation Firewall (NGFW) |
| Dynamic route exchange        | Azure Route Server                                 |
| Infrastructure automation     | Terraform                                          |

## **1.1 Document Purpose**

This document describes the target-state network architecture for NorthStar Financial Group's hybrid and multi-region Microsoft Azure environment.

The architecture provides resilient connectivity between two geographically distributed corporate data centres and their respective Azure regions.

The design establishes:

- Redundant private connectivity between on-premises data centres and Azure.
- Independent regional Azure hub-and-spoke network architectures.
- Centralized network security inspection using Palo Alto firewalls.
- Dynamic route exchange using Border Gateway Protocol (BGP) and Azure Route Server.
- Direct Azure-to-Azure regional connectivity using Global Virtual Network (VNet) Peering.
- Corporate WAN connectivity for data-centre-to-data-centre communication.
- Primary and backup connectivity using ExpressRoute and VPN.
- Controlled routing, network segmentation and infrastructure automation.

The document serves as the architecture baseline for subsequent Low-Level Design (LLD), Terraform implementation and operational documentation.

# **2. Executive Summary**

NorthStar Financial Group operates a distributed enterprise network spanning two primary geographical locations:

1. United States (US) Data Centre.
2. Europe Data Centre.

Both data centres are connected through a corporate Multiprotocol Label Switching (MPLS) network, which provides private enterprise connectivity between corporate locations.

Each data centre has redundant internet connectivity and redundant customer-edge routing infrastructure.

NorthStar is extending its infrastructure into Microsoft Azure across two geographical regions: US and Europe.

To support this hybrid-cloud architecture, the organization has adopted a regional hub-and-spoke network topology.

Each Azure region contains:

- A centralized Hub VNet.
- Multiple workload Spoke VNets.
- An ExpressRoute Virtual Network Gateway.
- A VPN Virtual Network Gateway.
- An Azure Route Server.
- A Palo Alto firewall deployment.

The two regional hub VNets are connected using Global VNet Peering.

The architecture deliberately separates the following traffic patterns:

| Traffic type                         | Intended connectivity path                                                       |
| ------------------------------------ | -------------------------------------------------------------------------------- |
| US Azure to US Data Centre           | US ExpressRoute                                                                  |
| Europe Azure to Europe Data Centre   | Europe ExpressRoute                                                              |
| US Azure to Europe Azure             | Global VNet Peering, with controlled NVA forwarding where inspection is required |
| US Data Centre to Europe Data Centre | Corporate MPLS WAN                                                               |
| US Azure to Europe Data Centre       | US ExpressRoute → US Data Centre → Corporate WAN → Europe Data Centre            |
| Europe Azure to US Data Centre       | Europe ExpressRoute → Europe Data Centre → Corporate WAN → US Data Centre        |

ExpressRoute is the preferred hybrid connectivity mechanism. Site-to-Site VPN provides an alternate connectivity path.

Palo Alto firewalls provide centralized network security inspection and controlled traffic forwarding. Azure Route Server facilitates dynamic route exchange between the regional network appliances and Azure virtual network gateways.

# **3. Business and Technical Objectives**

## **3.1 Business Objectives**

The architecture must:

1. Enable gradual migration of enterprise applications into Azure.
2. Maintain connectivity with existing corporate data centres.
3. Support applications deployed across multiple Azure regions.
4. Provide resilient network connectivity for business-critical workloads.
5. Maintain separation between corporate, cloud and workload network domains.
6. Support regulatory and security requirements applicable to financial services.
7. Provide a scalable foundation for future workload expansion.

## **3.2 Technical Objectives**

| ID     | Requirement                         | Design approach                                |
| ------ | ----------------------------------- | ---------------------------------------------- |
| NET-01 | Resilient hybrid connectivity       | ExpressRoute with redundant paths              |
| NET-02 | Backup connectivity                 | Site-to-Site VPN                               |
| NET-03 | Regional network isolation          | Independent regional hub VNets                 |
| NET-04 | Azure workload connectivity         | Regional hub-and-spoke                         |
| NET-05 | Cross-region Azure connectivity     | Global VNet Peering                            |
| NET-06 | Corporate inter-DC connectivity     | Existing MPLS WAN                              |
| NET-07 | Centralized security inspection     | Palo Alto NVA                                  |
| NET-08 | Dynamic route exchange              | Azure Route Server                             |
| NET-09 | Production/non-production isolation | Separate workload spokes and security policies |
| NET-10 | Routing resiliency                  | Redundant BGP paths and controlled failover    |
| NET-11 | Infrastructure automation           | Terraform                                      |
| NET-12 | Operational visibility              | Centralized monitoring and logging             |

# **4. Existing Network Environment**

## **4.1 US Data Centre**

The US data centre contains:

- Two Customer Edge (CE) routers.
- Two internet routers.
- Redundant internet leased-line connectivity.
- Core switching infrastructure.
- Spine-leaf network architecture.
- Internal corporate application and infrastructure networks.

Both CE routers connect to the corporate MPLS network.

The CE routers exchange routes with the internal core network using BGP.

The corporate MPLS network provides connectivity between the US and Europe data centres.

## **4.2 Europe Data Centre**

The Europe data centre follows a similar architecture.

It contains:

- Two CE routers.
- Two internet routers.
- Redundant internet leased-line connectivity.
- Core switching infrastructure.
- Internal application and infrastructure networks.

The Europe CE routers participate in corporate MPLS routing and exchange enterprise prefixes with the US data centre.

## **4.3 Corporate WAN**

The corporate WAN is the existing inter-data-centre connectivity backbone.

It provides:

- Private connectivity between US and Europe.
- Enterprise route exchange.
- Corporate network reachability.
- A controlled transit path between geographically distributed data centres.

The corporate WAN is not intended to become the default transit mechanism for Azure-to-Azure communication.

# **5. Target-State Architecture**

## **5.1 Architecture Overview**

The target-state architecture consists of two independent Azure regional network environments.

Each region follows a hub-and-spoke topology.

The regional hubs provide:

- Hybrid connectivity.
- Network security inspection.
- Dynamic route exchange.
- Shared network services.
- Connectivity to regional workloads.

The two regional hub VNets are connected through Global VNet Peering.

The following logical architecture represents the target state.

```
                     NORTHSTAR FINANCIAL GROUP
                 MULTI-REGION HYBRID NETWORK
                              |
             +----------------+----------------+
             |                                 |
       US CORPORATE NETWORK              EUROPE CORPORATE NETWORK
             |                                 |
       +-----+------+                    +-----+------+
       | US DC      |                    | Europe DC  |
       |             |                    |            |
       | CE1 / CE2   |                    | CE1 / CE2  |
       | Internet R1 |                    | Internet R1|
       | Internet R2 |                    | Internet R2|
       +------+------+                    +------+-----+
              |                                  |
              +---------- CORPORATE WAN ---------+
                    MPLS / Enterprise Routing

              |                                  |
        EXPRESSROUTE                       EXPRESSROUTE
        PROVIDER PATH                      PROVIDER PATH
              |                                  |
    +---------+----------+             +---------+----------+
    |                    |             |                    |
+---+--------------------+---+     +---+--------------------+---+
|       AZURE US REGION      |     |     AZURE EUROPE REGION     |
|                            |     |                            |
|       US HUB VNET          |     |       EUROPE HUB VNET       |
|                            |     |                            |
|  ExpressRoute Gateway      |     |  ExpressRoute Gateway      |
|  VPN Gateway               |     |  VPN Gateway               |
|  Azure Route Server        |     |  Azure Route Server        |
|  Palo Alto NVA HA Pair     |     |  Palo Alto NVA HA Pair     |
|                            |     |                            |
|  US Spoke VNets            |     |  Europe Spoke VNets        |
|  - Application             |     |  - Application             |
|  - Data                    |     |  - Data                    |
|  - Non-production          |     |  - Non-production          |
+-------------+--------------+     +--------------+-------------+
              |                                   |
              +------ GLOBAL VNET PEERING --------+
                     Azure-to-Azure connectivity
```

The detailed architecture diagram should be maintained separately as a visual companion to this document.

## **5.2 Architectural Principles**

The architecture follows these principles:

**Regional independence**

Each region maintains its own hybrid connectivity, network security and routing infrastructure.

**Centralized network security**

Workload traffic requiring inspection is routed through the regional Palo Alto firewalls.

**Explicit routing boundaries**

Corporate WAN, ExpressRoute, VPN and Global VNet Peering have distinct routing responsibilities.

**Dynamic route management**

BGP and Azure Route Server reduce the requirement for manually maintaining individual network prefixes.

**Controlled inter-region communication**

Azure-to-Azure traffic and data-centre-to-data-centre traffic follow separate connectivity paths.

**Infrastructure as Code (IaC)**

Azure networking infrastructure is provisioned and managed using Terraform.

# **6. Azure Network Architecture**

## **6.1 Regional Hub-and-Spoke Design**

Each Azure region contains one central Hub VNet and multiple Spoke VNets.

The Hub VNet provides shared network connectivity and security services.

Spoke VNets host application workloads and supporting infrastructure.

### **US Region**

| Resource             | Proposed name      | Address space |
| -------------------- | ------------------ | ------------- |
| Hub VNet             | vnet-ns-hub-us     | 10.64.0.0/16  |
| Application Spoke    | vnet-ns-app-us     | 10.65.0.0/16  |
| Data Spoke           | vnet-ns-data-us    | 10.66.0.0/16  |
| Non-production Spoke | vnet-ns-nonprod-us | 10.67.0.0/16  |

### **Europe Region**

| Resource             | Proposed name      | Address space |
| -------------------- | ------------------ | ------------- |
| Hub VNet             | vnet-ns-hub-eu     | 10.80.0.0/16  |
| Application Spoke    | vnet-ns-app-eu     | 10.81.0.0/16  |
| Data Spoke           | vnet-ns-data-eu    | 10.82.0.0/16  |
| Non-production Spoke | vnet-ns-nonprod-eu | 10.83.0.0/16  |

These are illustrative address ranges. They must be validated against all existing corporate, MPLS, Azure and future cloud address allocations before implementation.

## **6.2 Hub VNet Components**

Each regional hub contains the following components:

| Component              | Purpose                                                   |
| ---------------------- | --------------------------------------------------------- |
| ExpressRoute Gateway   | Private connectivity to the regional ExpressRoute circuit |
| VPN Gateway            | Backup hybrid connectivity                                |
| Azure Route Server     | Dynamic route exchange                                    |
| Palo Alto NVA          | Centralized network security and traffic forwarding       |
| GatewaySubnet          | Dedicated subnet for virtual network gateways             |
| RouteServerSubnet      | Dedicated subnet for Azure Route Server                   |
| Firewall/NVA subnet    | Dedicated network appliance deployment                    |
| Shared services subnet | DNS and other shared network services, where required     |

The ExpressRoute Gateway, VPN Gateway and Route Server must be deployed in accordance with Azure's subnet and coexistence requirements.

## **6.3 Spoke Connectivity**

Spoke VNets are connected to their regional Hub VNet using VNet Peering.

Spoke-to-hub connectivity supports:

- Access to shared network services.
- Centralized security inspection.
- Hybrid connectivity.
- Controlled access to other regional resources.

Spokes are not directly peered with each other unless a specific application requirement justifies that relationship.

User Defined Routes (UDRs) direct selected traffic to the Palo Alto NVA.

# **7. ExpressRoute Architecture**

## **7.1 Overview**

ExpressRoute provides private connectivity between NorthStar's corporate data centres and Microsoft Azure.

The design uses a service provider to provision connectivity between the corporate CE routers and Microsoft's edge infrastructure.

Each regional Azure hub has an ExpressRoute Virtual Network Gateway connected to its corresponding ExpressRoute circuit.

## **7.2 Physical Connectivity**

The provider supplies redundant connectivity paths.

For the proposed Metro arrangement:

- CE Router 1 connects to Provider Edge 1.
- CE Router 2 connects to Provider Edge 2.
- The paths use separate physical connectivity.
- The provider delivers connectivity across two peering locations as specified in the service design.
- BGP sessions are established between customer and provider edge routers.

Both paths operate actively, subject to provider circuit design and routing configuration.

The exact topology must be validated against the provider's Metro service offering.

**Important resiliency distinction:** A single Metro ExpressRoute circuit with redundant paths across two locations provides a different resiliency level from two independent ExpressRoute circuits at separate peering locations. Microsoft's maximum-resiliency recommendation is two circuits in different peering locations. NorthStar must confirm which service model it has purchased. [Microsoft ExpressRoute resiliency guidance](https://learn.microsoft.com/en-us/azure/expressroute/secure-expressroute?utm_source=chatgpt.com).

## **7.3 Logical ExpressRoute Components**

The following resources participate in the connectivity:

1. Customer Edge Router.
2. Provider Edge Router.
3. Connectivity Provider Network.
4. Microsoft Enterprise Edge (MSEE) infrastructure.
5. ExpressRoute Circuit resource.
6. Azure ExpressRoute Virtual Network Gateway.
7. ExpressRoute Gateway Connection resource.

The ExpressRoute circuit is a logical Azure resource. It is not itself a physical router or cable.

## **7.4 Primary and Secondary Connectivity**

Both redundant connectivity paths should be operational under normal conditions.

The customer edge routers should learn Azure prefixes over the available ExpressRoute BGP sessions.

Where the BGP paths satisfy the router's multipath requirements, the core network can use Equal-Cost Multi-Path (ECMP) forwarding.

The design must account for:

- BGP path selection.
- Multipath configuration.
- Link failure detection.
- Route withdrawal.
- Provider-side failure detection.
- Traffic convergence.
- Failback behaviour.

## **7.5 ExpressRoute Routing**

The US ExpressRoute Gateway learns:

- US data-centre prefixes.
- Approved Europe data-centre prefixes reachable through the corporate WAN.

The Europe ExpressRoute Gateway learns:

- Europe data-centre prefixes.
- Approved US data-centre prefixes reachable through the corporate WAN.

This enables cross-region Azure-to-data-centre communication through the corporate WAN.

The route advertisements must be controlled through CE routing policies.

# **8. VPN Connectivity Architecture**

## **8.1 Overview**

Site-to-Site (S2S) VPN provides an alternative hybrid connectivity path between Azure and the corporate network.

Each regional hub contains an Azure VPN Gateway.

The VPN gateways connect to the corporate internet routers through redundant Internet Protocol Security (IPsec) tunnels.

## **8.2 VPN Design**

The intended design includes:

- Active-Active VPN Gateway deployment.
- Two redundant IPsec tunnels.
- BGP route exchange where required.
- Independent internet connectivity at each data centre.
- VPN connectivity configured as the secondary path to ExpressRoute.

## **8.3 Routing Preference**

ExpressRoute is the preferred hybrid connectivity path.

VPN is the alternate path.

The design uses routing attributes and policy to prefer ExpressRoute during normal operation.

Potential mechanisms include:

- BGP Local Preference.
- AS Path Prepending.
- Azure Route Server routing preference.
- Route filtering.
- Controlled route advertisement.

AS Path Prepending should be implemented on the customer-controlled routers advertising the VPN-learned routes, not assumed to be a configurable feature of the Azure VPN Gateway.

## **8.4 VPN Failover**

The VPN path should become available when the preferred ExpressRoute path is unavailable.

Failover must be validated against:

- BGP session failure.
- Physical link failure.
- Provider network failure.
- Route withdrawal.
- VPN tunnel failure.
- Asymmetric routing.
- Firewall session handling.

VPN failover is not considered proven merely because IPsec tunnels are established.

# **9. Azure Route Server Architecture**

## **9.1 Overview**

Azure Route Server provides managed BGP route exchange between Azure virtual network gateways and Network Virtual Appliances (NVAs).

It is deployed in the regional Hub VNet.

Azure Route Server does not forward application packets. It operates in the routing control plane.

## **9.2 Deployment**

Each regional hub contains an independent Azure Route Server.

| Setting            | US                | Europe            |
| ------------------ | ----------------- | ----------------- |
| Resource name      | ars-ns-us         | ars-ns-eu         |
| Subnet             | RouteServerSubnet | RouteServerSubnet |
| ASN                | 65515             | 65515             |
| Branch-to-Branch   | Enabled           | Enabled           |
| Routing preference | ExpressRoute      | ExpressRoute      |

The Route Server ASN is Azure-reserved.

## **9.3 Branch-to-Branch Route Exchange**

Branch-to-Branch enables route exchange between supported virtual network gateways and NVAs through Azure Route Server.

In NorthStar's design, this allows:

- ExpressRoute-learned routes to reach Palo Alto.
- VPN-learned routes to reach Palo Alto.
- Approved NVA-advertised routes to reach the virtual network gateways.
- Dynamic route exchange between supported connectivity components.

The Route Server and the Palo Alto appliances establish BGP peering using private IP addresses.

The Palo Alto appliances use their own customer-assigned ASNs, distinct from `65515`.

## **9.4 VPN Gateway Requirements**

For Azure Route Server integration, Microsoft requires the VPN Gateway to:

- Operate in Active-Active mode.
- Use ASN `65515`.

BGP does not have to be enabled on the VPN Gateway merely to communicate with Route Server.

However, if NorthStar wants the VPN Gateway to dynamically learn on-premises routes through BGP, BGP must also be configured on the on-premises VPN connection.

[Microsoft: Configure and manage Azure Route Server](https://learn.microsoft.com/en-us/azure/route-server/configure-route-server?utm_source=chatgpt.com)

## **9.5 Routing Preference**

The Route Server routing preference determines which route source is preferred when competing routes are received.

NorthStar's proposed selection is ExpressRoute.

| Preference   | Behaviour                  |
| ------------ | -------------------------- |
| ExpressRoute | Prefer ExpressRoute routes |
| VPN          | Prefer VPN routes          |
| AS Path      | Prefer shorter AS Path     |

The selection must be tested with actual route advertisements and route attributes.

## **9.6 Regional Route Exchange**

Each regional Route Server exchanges routes with its local gateways and NVA peers.

The US and Europe Route Servers do not automatically exchange routes with each other through Global VNet Peering.

If dynamic inter-region NVA route exchange is required, an explicit NVA-to-NVA routing relationship must be designed.

NorthStar does not depend on that mechanism for corporate WAN transit.

[Microsoft: ExpressRoute and VPN integration with Azure Route Server](https://learn.microsoft.com/en-us/azure/route-server/expressroute-vpn-support?utm_source=chatgpt.com)

# **10. Palo Alto Network Security Architecture**

## **10.1 Overview**

Palo Alto Networks firewalls provide centralized network security inspection in each regional hub.

The deployment is intended to use a high-availability firewall architecture.

The exact high-availability model, licensing, supported Azure deployment architecture and routing integration must be finalized with Palo Alto's Azure deployment guidance.

## **10.2 Responsibilities**

The Palo Alto appliances provide:

- Stateful firewall inspection.
- Network segmentation.
- Application-aware security policies.
- Traffic filtering.
- Controlled hybrid connectivity.
- Inter-region traffic inspection where required.
- Routing between connected network domains.

## **10.3 BGP Integration**

Each regional Palo Alto NVA peers with both Azure Route Server instances.

Illustrative ASNs:

| Component                | Example ASN |
| ------------------------ | ----------- |
| Azure Route Server       | 65515       |
| US Palo Alto             | 65030       |
| Europe Palo Alto         | 65031       |
| US Corporate Network     | 65010       |
| Europe Corporate Network | 65020       |

These values are illustrative.

The Palo Alto appliances must not advertise routes containing Azure Route Server's reserved ASN in the AS_PATH.

The BGP design must include:

- Route filtering.
- Prefix validation.
- Next-hop reachability.
- Route redistribution policy.
- BGP multipath considerations.
- Failover behaviour.

## **10.4 Security Zones**

The following logical security zones are proposed:

| Zone            | Purpose                             |
| --------------- | ----------------------------------- |
| Trust           | Internal Azure workload networks    |
| Untrust         | Internet-facing networks            |
| Hybrid          | Corporate connectivity              |
| Inter-Region    | Cross-region Azure communication    |
| Shared Services | Centralized infrastructure services |
| Management      | Firewall and network administration |

The final zone model must align with application segmentation and regulatory requirements.

# **11. Global VNet Peering Architecture**

## **11.1 Overview**

The US and Europe hub VNets are connected using Global VNet Peering.

This provides private connectivity between the Azure regions over Microsoft's backbone.

The peering is intended to support Azure-to-Azure regional communication.

It is independent of the corporate MPLS network.

## **11.2 Connectivity Model**

The architecture includes:

- US Hub VNet ↔ Europe Hub VNet.
- Regional spoke-to-hub peering.
- Controlled traffic forwarding through regional Palo Alto appliances where inspection is required.

## **11.3 Traffic Flow**

For inspected cross-region workload traffic:

1. US workload sends traffic to its regional Palo Alto using a UDR.
2. US Palo Alto inspects the traffic.
3. US Palo Alto forwards traffic over the Global VNet Peering path towards the Europe Palo Alto.
4. Europe Palo Alto applies the required security policy.
5. Europe Palo Alto forwards traffic to the destination Europe spoke.

The return path must be designed explicitly.

## **11.4 Important Limitations**

Global VNet Peering is non-transitive.

The existence of US-to-Europe hub peering does not automatically provide:

- Spoke-to-spoke transit through the hubs.
- ExpressRoute gateway transit.
- VPN gateway transit.
- Route Server-to-Route Server route exchange.

If traffic is to traverse between regional NVAs, the UDRs, peerings, NVA routing tables and return paths must be explicitly configured.

Global VNet Peering does not automatically create a BGP adjacency between the two Palo Alto appliances.

[Microsoft: Virtual Network Peering](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-peering-overview?utm_source=chatgpt.com)

# **12. Corporate WAN Architecture**

## **12.1 Overview**

The corporate WAN remains the authoritative inter-data-centre connectivity backbone.

US and Europe data centres exchange corporate routes through the existing MPLS network.

The WAN is used for data-centre-to-data-centre communication.

It is not the intended transit path for Azure-to-Azure regional traffic.

## **12.2 Routing Responsibilities**

The corporate WAN must maintain reachability to:

- US corporate networks.
- Europe corporate networks.
- US Azure prefixes.
- Europe Azure prefixes.

Route advertisements must be controlled to prevent unintended regional transit.

## **12.3 Regional Prefix Advertisement**

The US CE routers advertise approved US and Europe data-centre prefixes into the US ExpressRoute connection.

The Europe CE routers advertise approved Europe and US data-centre prefixes into the Europe ExpressRoute connection.

Azure-to-Azure workload prefixes are not automatically advertised between regions through the corporate WAN.

The routing policies must prevent accidental route leakage between:

- Corporate WAN.
- ExpressRoute.
- VPN.
- Global VNet Peering.

# **13. End-to-End Traffic Flow**

## **13.1 US Azure to US Data Centre**

```
US Application Spoke
        |
        v
US Palo Alto Firewall
        |
        v
US ExpressRoute Gateway
        |
        v
US ExpressRoute Circuit
        |
        v
Provider Network
        |
        v
US Customer Edge Router
        |
        v
US Data Centre
```

## **13.2 Europe Azure to Europe Data Centre**

```
Europe Application Spoke
        |
        v
Europe Palo Alto Firewall
        |
        v
Europe ExpressRoute Gateway
        |
        v
Europe ExpressRoute Circuit
        |
        v
Provider Network
        |
        v
Europe Customer Edge Router
        |
        v
Europe Data Centre
```

## **13.3 US Azure to Europe Data Centre**

```
US Application Spoke
        |
        v
US Palo Alto Firewall
        |
        v
US ExpressRoute Gateway
        |
        v
US ExpressRoute Circuit
        |
        v
US Customer Edge Router
        |
        v
Corporate MPLS WAN
        |
        v
Europe Customer Edge Router
        |
        v
Europe Data Centre
```

## **13.4 Europe Azure to US Data Centre**

```
Europe Application Spoke
        |
        v
Europe Palo Alto Firewall
        |
        v
Europe ExpressRoute Gateway
        |
        v
Europe ExpressRoute Circuit
        |
        v
Europe Customer Edge Router
        |
        v
Corporate MPLS WAN
        |
        v
US Customer Edge Router
        |
        v
US Data Centre
```

## **13.5 US Azure to Europe Azure**

```
US Application Spoke
        |
        v
US Palo Alto Firewall
        |
        v
Global VNet Peering
        |
        v
Europe Palo Alto Firewall
        |
        v
Europe Application Spoke
```

This example represents an inspected cross-region path. Direct workload communication may use Global VNet Peering without firewall transit where the security policy explicitly permits it.

# **14. Routing Design**

## **14.1 Routing Protocol**

BGP is the primary dynamic routing protocol used across the hybrid connectivity environment.

It provides:

- Dynamic prefix exchange.
- Route withdrawal.
- Path selection.
- Redundant path selection.
- Route summarization.
- Policy-based route advertisement.

## **14.2 Routing Domains**

The design contains the following logical routing domains:

| Domain           | Responsibility                         |
| ---------------- | -------------------------------------- |
| US Corporate     | US and enterprise corporate routes     |
| Europe Corporate | Europe and enterprise corporate routes |
| US Azure         | US regional Azure workload routes      |
| Europe Azure     | Europe regional Azure workload routes  |
| Global Azure     | Approved cross-region Azure routes     |

The domains must be connected through explicit routing policies.

## **14.3 Route Advertisement Policy**

The following table describes the intended route advertisements.

| Source              | Destination         | Advertised prefixes                                |
| ------------------- | ------------------- | -------------------------------------------------- |
| US CE               | US ExpressRoute     | Approved US and Europe corporate prefixes          |
| Europe CE           | Europe ExpressRoute | Approved Europe and US corporate prefixes          |
| US Palo Alto        | US Route Server     | Approved US Azure and inspected network routes     |
| Europe Palo Alto    | Europe Route Server | Approved Europe Azure and inspected network routes |
| US Route Server     | US Palo Alto        | Routes learned from US gateways                    |
| Europe Route Server | Europe Palo Alto    | Routes learned from Europe gateways                |

Actual advertisements must be controlled by prefix filters, route maps and BGP communities where appropriate.

## **14.4 Routing Preference**

ExpressRoute is the preferred connectivity mechanism.

VPN provides backup connectivity.

The following mechanisms may be used:

- BGP Local Preference within corporate routing domains.
- AS Path Prepending on customer-controlled VPN route advertisements.
- Azure Route Server routing preference.
- Prefix filtering.
- Route withdrawal based on BGP session or reachability failure.

The design must not rely on AS Path Prepending alone as a complete failure-detection mechanism.

## **14.5 ECMP**

The CE routers may advertise the same regional Azure summary prefix to the core switches.

Where BGP multipath conditions are satisfied, the core switches can install multiple eligible next hops.

This allows traffic distribution across both ExpressRoute paths.

ECMP configuration and hashing behaviour depend on the selected router platform.

# **15. Network Security and Segmentation**

## **15.1 Security Principles**

The network security design follows:

- Least-privilege access.
- Explicit traffic authorization.
- Network segmentation.
- Centralized inspection.
- Controlled routing.
- Management-plane isolation.
- Secure administrative access.

## **15.2 Traffic Inspection**

The Palo Alto firewalls inspect traffic crossing the designated security boundaries.

Inspection is required for:

- Workload-to-corporate communication.
- Corporate-to-workload communication.
- Approved inter-region workload communication.
- Management access.
- Other traffic classified as requiring centralized inspection.

## **15.3 Network Segmentation**

Production, non-production and shared services are separated using dedicated spokes and security policies.

Production workloads must not have unrestricted access to non-production networks.

The firewalls enforce the approved communication policy.

## **15.4 Network Security Controls**

| Control                        | Purpose                                |
| ------------------------------ | -------------------------------------- |
| Palo Alto firewall policies    | Stateful traffic inspection            |
| Network Security Groups (NSGs) | Subnet and network-interface filtering |
| UDRs                           | Traffic steering                       |
| BGP route filters              | Control route advertisements           |
| Azure RBAC                     | Resource access control                |
| Private connectivity           | Reduce public exposure                 |
| Centralized logging            | Security and operational visibility    |

# **16. High Availability and Resiliency**

## **16.1 Design Objectives**

The network must minimize single points of failure across:

- Physical connectivity.
- Provider infrastructure.
- Routing infrastructure.
- Azure gateways.
- Firewall appliances.
- Corporate WAN.
- Regional network services.

## **16.2 Resiliency Matrix**

| Component                  | Resiliency approach                                                     |
| -------------------------- | ----------------------------------------------------------------------- |
| CE routers                 | Dual routers                                                            |
| Internet routers           | Dual routers                                                            |
| Internet connectivity      | Independent leased lines                                                |
| ExpressRoute               | Redundant provider paths; additional independent circuit where required |
| VPN                        | Active-Active gateway and redundant IPsec tunnels                       |
| Azure ExpressRoute Gateway | Availability Zone-capable SKU where supported                           |
| Palo Alto                  | Supported high-availability deployment                                  |
| Azure Route Server         | Managed redundant service                                               |
| VNet Peering               | Regional and global peering                                             |
| Corporate WAN              | Redundant provider paths and routing                                    |

## **16.3 Failure Scenarios**

| Failure                              | Expected behaviour                                                                                         |
| ------------------------------------ | ---------------------------------------------------------------------------------------------------------- |
| CE1-to-PE1 failure                   | CE2 path continues carrying traffic                                                                        |
| One ExpressRoute BGP session failure | Remaining healthy path is used                                                                             |
| Entire ExpressRoute circuit failure  | VPN becomes the alternate path, subject to successful route convergence                                    |
| One VPN tunnel failure               | Remaining tunnel continues                                                                                 |
| Palo Alto appliance failure          | Supported HA deployment maintains service                                                                  |
| Route Server peer failure            | Remaining Route Server peer maintains route exchange where correctly configured                            |
| Global VNet Peering failure          | Cross-region Azure communication through that peering is interrupted                                       |
| Corporate WAN failure                | Data-centre-to-data-centre communication is affected                                                       |
| US Data Centre outage                | US Azure-to-Europe DC transit through US DC is unavailable unless an alternate path is explicitly designed |

## **16.4 Recovery Considerations**

Failover behaviour must be tested under controlled conditions.

Testing must include:

- Physical link failures.
- BGP session failures.
- Provider failures.
- VPN tunnel failures.
- Firewall failover.
- Route withdrawal.
- Route re-advertisement.
- Asymmetric traffic scenarios.
- End-to-end application connectivity.

# **17. DNS and Shared Network Services**

The regional hub architecture should provide the foundation for centralized DNS and shared network services.

The detailed DNS design is outside the immediate connectivity scope but should address:

- Corporate DNS forwarding.
- Azure Private DNS zones.
- Private Endpoint name resolution.
- Regional DNS availability.
- Conditional forwarding.
- Cross-region name resolution.
- DNS failover.

DNS must remain available during regional connectivity failures where business requirements demand it.

# **18. Network Monitoring and Operations**

## **18.1 Monitoring Requirements**

The network operations team must have visibility into:

- ExpressRoute circuit health.
- BGP session state.
- VPN tunnel health.
- Azure Route Server learned routes.
- Palo Alto firewall health.
- CE router availability.
- WAN path availability.
- VNet Peering status.
- Route propagation.
- Traffic throughput.
- Packet drops.
- Latency and packet loss.

## **18.2 Azure Monitoring Services**

The following Azure services are candidates:

| Service                            | Purpose                   |
| ---------------------------------- | ------------------------- |
| Azure Monitor                      | Metrics and alerting      |
| Network Watcher                    | Network diagnostics       |
| Network Watcher Connection Monitor | Connectivity monitoring   |
| Azure Resource Health              | Resource availability     |
| Log Analytics Workspace            | Centralized log analysis  |
| Azure Monitor Alerts               | Operational notifications |

Palo Alto telemetry and corporate network monitoring must also be integrated with the enterprise monitoring platform.

# **19. Infrastructure Automation**

## **19.1 Terraform**

Terraform is the preferred Infrastructure as Code (IaC) solution for provisioning the Azure networking environment.

The implementation should be modular and reusable.

## **19.2 Proposed Repository Structure**

```
northstar-network-architecture/
│
├── README.md
│
├── docs/
│   ├── HLD.md
│   ├── LLD.md
│   ├── architecture-decisions.md
│   ├── routing-design.md
│   ├── security-design.md
│   └── failure-scenarios.md
│
├── diagrams/
│   ├── target-architecture.png
│   ├── regional-connectivity.png
│   └── routing-flows.png
│
├── terraform/
│   ├── modules/
│   │   ├── vnet/
│   │   ├── vnet-peering/
│   │   ├── route-table/
│   │   ├── expressroute-gateway/
│   │   ├── vpn-gateway/
│   │   ├── route-server/
│   │   └── network-security/
│   │
│   ├── environments/
│   │   ├── us/
│   │   └── europe/
│   │
│   └── backend/
│
└── tests/
    ├── connectivity/
    ├── routing/
    └── failover/
```

## **19.3 Automation Requirements**

Terraform should manage:

- Resource groups.
- VNets and subnets.
- VNet Peering.
- Route tables.
- Network Security Groups.
- ExpressRoute Gateway resources.
- VPN Gateway resources.
- Azure Route Server.
- Gateway connections.
- Monitoring and diagnostics.

Provider-specific ExpressRoute provisioning and Palo Alto configuration may require additional automation and provider integrations.

Terraform state must be stored in a persistent, protected backend. It must not be destroyed when the temporary lab infrastructure is removed.

# **20. Assumptions and Constraints**

The following assumptions apply to this HLD:

1. NorthStar has two established corporate data centres.
2. Both data centres are connected through a corporate MPLS network.
3. Both data centres have redundant internet connectivity.
4. Both data centres have redundant CE routers.
5. ExpressRoute connectivity is provisioned through a service provider.
6. The provider offers redundant Metro connectivity.
7. Each Azure region has an independent Hub VNet.
8. Each region contains ExpressRoute and VPN gateways.
9. Each region contains Azure Route Server.
10. Each region uses Palo Alto NVAs.
11. The US and Europe hub VNets have Global VNet Peering.
12. Corporate WAN remains the data-centre-to-data-centre transit mechanism.
13. Azure-to-Azure traffic uses the Global VNet Peering architecture.
14. Regional routing policies prevent unintended route leakage.
15. All address ranges are illustrative and subject to overlap validation.

# **21. Risks and Design Considerations**

| Risk                                  | Potential impact                    | Mitigation                            |
| ------------------------------------- | ----------------------------------- | ------------------------------------- |
| Corporate WAN outage                  | Inter-DC communication failure      | Redundant WAN connectivity            |
| ExpressRoute provider outage          | Hybrid connectivity disruption      | Independent circuits and VPN backup   |
| Incorrect BGP advertisements          | Routing loops or unintended transit | Route filtering and prefix validation |
| Asymmetric routing                    | Stateful firewall session failure   | Explicit return-path engineering      |
| Global peering misconfiguration       | Cross-region connectivity failure   | Validate peering and route tables     |
| Route Server route propagation errors | Missing or incorrect routes         | Verify learned and advertised routes  |
| Address-space overlap                 | Routing ambiguity                   | Enterprise IP address management      |
| Firewall HA failure                   | Network security interruption       | Validate supported HA architecture    |
| Incorrect failover preference         | Unintended traffic path             | Controlled routing policy and testing |
| DNS dependency failure                | Application connectivity disruption | Regional DNS resiliency               |

# **22. Outstanding Design Decisions**

The following items require further validation before the architecture can be treated as implementation-ready.

| ID     | Decision                                                                              | Status                        |
| ------ | ------------------------------------------------------------------------------------- | ----------------------------- |
| ADR-01 | Confirm ExpressRoute Metro service topology and resiliency classification             | Pending provider confirmation |
| ADR-02 | Determine whether two independent circuits at separate peering locations are required | Pending                       |
| ADR-03 | Finalize ExpressRoute Gateway SKU in each region                                      | Pending                       |
| ADR-04 | Finalize VPN Gateway SKU and Active-Active configuration                              | Pending                       |
| ADR-05 | Finalize Palo Alto HA deployment model                                                | Pending                       |
| ADR-06 | Confirm Route Server route exchange and NVA peer configuration                        | Pending                       |
| ADR-07 | Define exact BGP prefix advertisement policies                                        | Pending                       |
| ADR-08 | Finalize global VNet peering route-steering design                                    | Pending                       |
| ADR-09 | Finalize firewall return-path symmetry                                                | Pending                       |
| ADR-10 | Define monitoring and operational alerting                                            | Pending                       |
| ADR-11 | Finalize DNS and Private Endpoint architecture                                        | Pending                       |
| ADR-12 | Define disaster recovery and regional failure behaviour                               | Pending                       |

# **23. Architecture Acceptance Criteria**

The architecture will be considered ready for detailed design when the following criteria are satisfied:

- Both regional hub VNets are defined.
- All workload spokes and address ranges are allocated.
- Regional VNet Peering is validated.
- Global VNet Peering is validated.
- ExpressRoute provider topology is confirmed.
- ExpressRoute primary and secondary paths are validated.
- VPN backup connectivity is validated.
- Palo Alto HA architecture is finalized.
- Azure Route Server integration is validated.
- Branch-to-Branch route exchange is verified.
- BGP route advertisements are documented.
- Route filtering and segmentation policies are finalized.
- Corporate WAN transit is validated.
- Azure-to-Azure routing is validated independently.
- Return-path symmetry is verified.
- Failover and recovery scenarios are tested.
- Monitoring and alerting are implemented.
- Terraform deployment is repeatable.

# **24. Reference Architecture and Documentation**

The following Microsoft documentation should be used when developing the Low-Level Design and validating the implementation.

| Topic                            | Documentation                                                                                                                                     |
| -------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| Azure hub-and-spoke networking   | [Hub-spoke network topology](https://learn.microsoft.com/en-us/azure/architecture/networking/architecture/hub-spoke?utm_source=chatgpt.com)       |
| ExpressRoute architecture        | [ExpressRoute overview](https://learn.microsoft.com/en-us/azure/expressroute/expressroute-introduction?utm_source=chatgpt.com)                    |
| ExpressRoute resiliency          | [Secure your ExpressRoute deployment](https://learn.microsoft.com/en-us/azure/expressroute/secure-expressroute?utm_source=chatgpt.com)            |
| ExpressRoute circuit and peering | [ExpressRoute circuits and peerings](https://learn.microsoft.com/en-us/azure/expressroute/expressroute-circuit-peerings?utm_source=chatgpt.com)   |
| Azure Route Server               | [Configure and manage Route Server](https://learn.microsoft.com/en-us/azure/route-server/configure-route-server?utm_source=chatgpt.com)           |
| Route Server and gateways        | [Route Server ExpressRoute and VPN support](https://learn.microsoft.com/en-us/azure/route-server/expressroute-vpn-support?utm_source=chatgpt.com) |
| Route Server and NVA             | [BGP peering with an NVA](https://learn.microsoft.com/en-us/azure/route-server/peer-route-server-with-virtual-appliance?utm_source=chatgpt.com)   |
| Global VNet Peering              | [Virtual Network Peering](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-peering-overview?utm_source=chatgpt.com)        |
| VPN Gateway                      | [Azure VPN Gateway documentation](https://learn.microsoft.com/en-us/azure/vpn-gateway/vpn-gateway-about-vpngateways?utm_source=chatgpt.com)       |
| Network security                 | [Azure network security](https://learn.microsoft.com/en-us/azure/security/fundamentals/network-overview?utm_source=chatgpt.com)                   |
| Terraform                        | [AzureRM Terraform provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs?utm_source=chatgpt.com)                        |

# **25. Conclusion**

The proposed NorthStar network architecture establishes a resilient hybrid connectivity foundation across two Azure regions and two corporate data centres.

The design uses independent regional hub-and-spoke networks, redundant ExpressRoute connectivity, VPN backup, Palo Alto network security appliances and Azure Route Server for dynamic route exchange.

Global VNet Peering provides the direct Azure-to-Azure regional connectivity path, while the existing corporate WAN remains responsible for data-centre-to-data-centre communication.

The architecture intentionally separates these connectivity domains to provide routing control, security enforcement, operational clarity and scalability.

The proposed design provides a foundation for future application migration, additional Azure regions and potential multi-cloud integration.

**Document status: Version 1.0 — Architecture baseline established. Detailed implementation decisions remain subject to validation and Low-Level Design.**

## **Important technical validation notes**

These are particularly important before using the document as an implementation blueprint:

1. **ExpressRoute resiliency:** Your provider's single Metro circuit with two physical paths should not automatically be described as maximum resiliency. Microsoft's maximum-resiliency design uses two independent circuits in different peering locations. Confirm the exact service model with the provider. [Microsoft guidance](https://learn.microsoft.com/en-us/azure/expressroute/secure-expressroute?utm_source=chatgpt.com).
2. **Route Server:** Branch-to-Branch must be enabled for the gateway-to-NVA route exchange described here. The VPN Gateway must be Active-Active and use ASN `65515`. BGP on the VPN Gateway is separately required if you want dynamic route learning from on-premises VPN peers. [Microsoft guidance](https://learn.microsoft.com/en-us/azure/route-server/expressroute-vpn-support?utm_source=chatgpt.com).
3. **Global VNet Peering:** Peering is non-transitive. The proposed inspected US-to-Europe spoke traffic path requires explicit UDRs and NVA forwarding; peering alone does not create that transit. [Microsoft guidance](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-peering-overview?utm_source=chatgpt.com).
4. **Palo Alto routing:** The NVA must advertise the required workload prefixes to Route Server and learn the approved corporate prefixes. The exact next-hop and return-path design must be validated against Palo Alto's supported Azure HA deployment model.
5. **ExpressRoute circuit connectivity:** The ExpressRoute circuit, gateway connection resource, provider provisioning and BGP peering are separate elements. They should be represented separately in the LLD.

**MAKE NOTES:** Preserve this HLD as the architecture baseline. As we progress, update the routing design, Architecture Decision Records (ADRs), diagrams and Terraform implementation to reflect validated decisions rather than silently changing the architecture.