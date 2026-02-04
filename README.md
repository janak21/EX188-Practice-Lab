# Red Hat Certified Specialist in Containers (EX188) Practice Lab

![License](https://img.shields.io/badge/license-MIT-blue)
![Platform](https://img.shields.io/badge/platform-Linux-lightgrey)
![Tool](https://img.shields.io/badge/tool-Podman-red)

A comprehensive, unofficial practice lab designed to simulate the **Red Hat Certified Specialist in Containers (EX188)** exam environment.

## 🎯 Exam Overview
The EX188 exam tests your ability to manage containers using Podman and OpenShift Container Platform (local context).

**Key Objectives:**
- [x] Managing containers and images with Podman
- [x] Creating custom images using Containerfiles
- [x] Managing persistent storage (volumes, bind mounts)
- [x] Managing networking (port mapping, container communication)
- [x] Working with Podman pods
- [x] Configuring container systemd services

## 🚀 Getting Started

### Prerequisites
- A Linux system (RHEL/Fedora/CentOS Stream preferred)
- **Podman** installed (`v4.0+`)
- **Internet access** (for initial setup)

### Installation
1.  Clone this repository (or copy the `ex188-lab` folder).
2.  Run the setup script to prepare the environment:
    ```bash
    cd ex188-lab
    ./lab-setup.sh
    ```
    *This pulls necessary base images and configures a local registry.*

---

## 📚 Exercises
Go through the exercises in order to build your skills.

| # | Topic | File |
|---|-------|------|
| 01 | **Container Basics** | [01-containers.md](exercises/01-containers.md) |
| 02 | **Image Management** | [02-images.md](exercises/02-images.md) |
| 03 | **Persistent Storage** | [03-storage.md](exercises/03-storage.md) |
| 04 | **Networking** | [04-networking.md](exercises/04-networking.md) |
| 05 | **Pods** | [05-pods.md](exercises/05-pods.md) |
| 06 | **Systemd** | [06-systemd.md](exercises/06-systemd.md) |
| 07 | **Advanced (Secrets, Skopeo, ARG)** | [07-advanced.md](exercises/07-advanced.md) |

---

## 🏆 Mock Exam
Once prepared, attempt the full mock exam.

- **File**: [mock-exam.md](mock-exam.md)
- **Format**: Interconnected "Snowball" Scenario.
- **Time Limit**: 2.5 Hours.
- **Constraint**: Tasks must be performed in order.

### ✅ Verification & Grading
We provide an automated grading tool to score your exercises and mock exam attempts.

1.  Perform an exercise or the mock exam.
2.  Run the centralized grader:
    ```bash
    ./grade-lab.sh
    ```
3.  Select the corresponding module from the menu and check for `[PASS]`.

---

## 🧹 Cleanup
To reset the lab (remove all containers, pods, volumes, networks, secrets, and built images):

```bash
./lab-clean.sh
```

---

## 💡 Real Exam Pro Tips
- **SELinux**: 90% of failures in storage questions are due to missing `:Z` (private) or `:z` (shared) labels.
- **Rootless Podman**: Remember that port numbers **< 1024** cannot be used by non-root users.
- **Systemd**: Always use the `--new` flag with `podman generate systemd`.
- **User Mode**: Enable lingering for user services: `loginctl enable-linger <user>`.

---

*Disclaimer: This project is not affiliated with Red Hat. "Red Hat" and "EX188" are trademarks of Red Hat, Inc.*
