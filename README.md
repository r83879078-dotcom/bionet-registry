An immutable conservation records system built on the Stacks blockchain using Clarity smart contracts. BioNet provides a decentralized platform for tracking biodiversity data, species conservation status, and scientific observations.

## Overview

BioNet creates a permanent, tamper-proof record of biodiversity data that can be used by researchers, conservation organizations, and governments to track species populations, conservation efforts, and environmental changes over time.

## Features

### Core Functionality
- **Species Registration**: Register new species with detailed taxonomic information
- **Conservation Status Tracking**: Monitor and update IUCN Red List conservation statuses
- **Scientific Observations**: Record field observations with location and timestamp data
- **Population Monitoring**: Track species population counts and trends
- **Habitat Mapping**: Associate species with specific habitat locations
- **Research Data Storage**: Store scientific research findings and citations

### Key Benefits
- **Immutability**: Once recorded, biodiversity data cannot be altered or deleted
- **Transparency**: All conservation records are publicly verifiable
- **Decentralization**: No single point of failure or control
- **Global Access**: Researchers worldwide can contribute and access data
- **Standardization**: Consistent data format across all entries

## Smart Contract Architecture

### Main Contract: `biodiversity-registry.clar`
- Species management and registration
- Conservation status updates
- Observation logging
- Population tracking
- Access control and permissions

## Data Models

### Species Record
- Scientific name (binomial nomenclature)
- Common name(s)
- Taxonomic classification
- Conservation status (IUCN Red List)
- Population estimates
- Habitat requirements
- Geographic range

### Observation Record
- Species identifier
- Observer credentials
- Location coordinates
- Observation date/time
- Population count
- Behavior notes
- Photo/evidence hashes

## Getting Started

### Prerequisites
- [Clarinet CLI](https://docs.hiro.so/clarinet) installed
- Basic understanding of Clarity smart contracts
- Scientific or conservation background recommended

### Installation
1. Clone this repository
2. Navigate to project directory
3. Run `clarinet check` to validate contracts
4. Deploy to local testnet for testing

### Usage Examples

#### Register a New Species
```clarity
(contract-call? .biodiversity-registry register-species 
  "Panthera tigris" 
  "Tiger" 
  "Endangered" 
  u3000 
  "Asia")
```

#### Log an Observation
```clarity
(contract-call? .biodiversity-registry log-observation 
  u1 
  u40123456 
  u74987654 
  u1634567890 
  u5 
  "Adult male spotted near water source")
```

#### Update Conservation Status
```clarity
(contract-call? .biodiversity-registry update-conservation-status 
  u1 
  "Critically Endangered")
```

## Conservation Status Classifications

Following IUCN Red List categories:
- **LC**: Least Concern
- **NT**: Near Threatened  
- **VU**: Vulnerable
- **EN**: Endangered
- **CR**: Critically Endangered
- **EW**: Extinct in the Wild
- **EX**: Extinct

## Contributing

BioNet welcomes contributions from:
- Conservation biologists
- Field researchers
- Wildlife photographers
- Citizen scientists
- Environmental organizations
- Government agencies

### Data Quality Standards
- GPS coordinates must be accurate to within 10 meters
- Population counts should include confidence intervals
- All observations must include date/time stamps
- Observer credentials must be verified
- Supporting evidence (photos/samples) encouraged

## Technical Specifications

### Blockchain
- **Network**: Stacks Blockchain
- **Language**: Clarity
- **Consensus**: Proof of Transfer (PoX)

### Data Storage
- On-chain: Critical metadata and hashes
- Off-chain: Large files (images, documents)
- IPFS integration for distributed file storage

## Roadmap

### Phase 1: Core Registry ✅
- Species registration
- Basic observation logging
- Conservation status tracking

### Phase 2: Advanced Features
- Geographic mapping integration
- Multi-language support
- Mobile app interface
- API endpoints

### Phase 3: Ecosystem Integration
- Integration with existing databases
- Government partnership protocols
- Academic research tools
- Conservation funding mechanisms

## Privacy and Ethics

### Data Protection
- No personally identifiable information stored on-chain
- Location data anonymization for sensitive species
- Researcher privacy protection protocols

### Ethical Guidelines
- Indigenous knowledge respect
- Fair access principles
- Conservation priority focus
- Scientific integrity standards

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contact

- **Project Team**: BioNet Development Team
- **Email**: team@bionet-registry.org
- **Documentation**: [docs.bionet-registry.org](https://docs.bionet-registry.org)
- **Community**: [Discord](https://discord.gg/bionet) | [Twitter](https://twitter.com/bionet_registry)

## Acknowledgments

- IUCN Red List for conservation status standards
- Global Biodiversity Information Facility (GBIF)
- Conservation biology research community
- Stacks blockchain ecosystem

---

*Building a more sustainable future through blockchain-powered conservation technology.* 🌍