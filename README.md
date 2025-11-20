# Pharmacy Insulin Pen Needle Disposal Program

A blockchain-based sharps safety platform providing disposal containers, coordinating returns, and ensuring safe needle disposal for diabetes patients.

## Overview

This platform delivers a comprehensive solution for managing insulin pen needle disposal programs. It enables pharmacies to distribute sharps containers, coordinate safe returns, track disposal volumes, educate patients, and prevent needlestick injuries through transparent and immutable record-keeping.

## Features

- **Container Distribution**: Issue sharps containers to patients with tracking
- **Return Coordination**: Manage safe return and collection of filled containers
- **Volume Tracking**: Monitor disposal volumes and participation rates
- **Patient Education**: Document educational interactions and safety training
- **Injury Prevention**: Track program effectiveness and safety metrics
- **Compliance Management**: Ensure regulatory compliance for medical waste disposal

## Smart Contract

### Needle Disposal Coordinator Contract

The `needle-disposal-coordinator` contract provides the following capabilities:

- Distribute sharps containers to registered patients
- Coordinate safe container returns to designated locations
- Track disposal volumes and program participation
- Document patient education and safety training sessions
- Monitor program effectiveness and injury prevention metrics
- Generate compliance reports and audit trails

## Use Cases

1. **Community Pharmacies**: Provide disposal services to diabetes patients
2. **Hospital Outpatient Programs**: Manage sharps disposal for insulin users
3. **Diabetes Education Centers**: Integrate disposal education with patient training
4. **Public Health Initiatives**: Track community-wide disposal program effectiveness
5. **Environmental Compliance**: Ensure proper medical waste handling

## Technical Stack

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet

## Getting Started

### Prerequisites

- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet))
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone https://github.com/tochiadewale/Pharmacy-insulin-pen-needle-disposal-program.git

# Navigate to project directory
cd Pharmacy-insulin-pen-needle-disposal-program

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Contract Usage

### Distributing a Container

```clarity
(contract-call? .needle-disposal-coordinator distribute-container 
    patient-id 
    container-type 
    capacity 
    distribution-location)
```

### Recording Container Return

```clarity
(contract-call? .needle-disposal-coordinator record-return 
    container-id 
    return-location 
    fill-level 
    timestamp)
```

### Documenting Patient Education

```clarity
(contract-call? .needle-disposal-coordinator log-education-session 
    patient-id 
    educator-id 
    topics-covered 
    duration)
```

### Tracking Disposal Volumes

```clarity
(contract-call? .needle-disposal-coordinator get-disposal-volume 
    location-id 
    period)
```

## Program Benefits

- **Safety**: Reduces needlestick injuries and improper disposal
- **Convenience**: Provides accessible disposal options for patients
- **Compliance**: Ensures regulatory adherence for medical waste
- **Environmental Protection**: Prevents sharps contamination
- **Patient Engagement**: Encourages participation through education
- **Data-Driven**: Tracks effectiveness and identifies improvement areas

## Safety Guidelines

Patients using this program should follow these best practices:
- Never recap needles before disposal
- Fill containers to designated line only
- Store containers away from children and pets
- Return filled containers promptly
- Attend educational sessions on safe handling

## Regulatory Compliance

This platform supports compliance with:
- EPA medical waste regulations
- State sharps disposal requirements
- OSHA bloodborne pathogen standards
- Local environmental protection ordinances

## Contributing

Contributions are welcome! Please follow standard Git workflow practices.

## License

MIT License

## Contact

For questions or support, please open an issue in the GitHub repository.

## Acknowledgments

Built with Clarinet and Clarity for the Stacks blockchain ecosystem, supporting public health and environmental safety initiatives.
