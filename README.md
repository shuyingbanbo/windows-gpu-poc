# Windows GPU on EKS — POC

Proves that process-isolated Windows containers can run CUDA on an EKS cluster
(Windows Server 2025 + NVIDIA Tesla T4 + WDDM driver). The GitHub Actions
workflow runs a fixed CUDA `deviceQuery` smoke test and reports PASS/FAIL.

## Result

```
Detected 1 CUDA Capable device(s)
Device 0: "Tesla T4"
CUDA Driver Version / Runtime Version: 13.2 / 11.6
CUDA Device Driver Mode: WDDM (Windows Display Driver Model)
Result = PASS
```

## Architecture

```
EKS cluster "windows-gpu-test" (IPv4, v1.35)
├─ Linux base node (t3a.large)     — Harbor + system components
└─ Windows GPU node (g4dn.xlarge)  — WDDM 595.97 + process-isolated CUDA
```

The device plugin exposes `directx.microsoft.com/display`, and the smoke test
Job requests one display device and runs CUDA `deviceQuery`.

## Why class:// instead of vpci-location-path

Server 2025's HCS rejects the `DeviceInstanceID` device-assignment type that
`vpci-location-path` maps to, with:

```
hcs::CreateComputeSystem ... The parameter is incorrect
```

`class://` maps to `DeviceInterfaceClass` (mount the whole display class), which
still works. The device plugin is a fork of
[Azure/Kubernetes-Windows-GPU-Device-Plugin](https://github.com/Azure/Kubernetes-Windows-GPU-Device-Plugin)
with this one change — see
[shuyingbanbo/Kubernetes-Windows-GPU-Device-Plugin](https://github.com/shuyingbanbo/Kubernetes-Windows-GPU-Device-Plugin)
(branch `class-guid-workaround`) for the code and the full root-cause analysis.

Related upstream issues:
- [microsoft/Windows-Containers#333](https://github.com/microsoft/Windows-Containers/issues/333) — vpci exposes all GPUs
- [microsoft/hcsshim#1902](https://github.com/microsoft/hcsshim/issues/1902) — maintainers recommend not depending on vpci

## Cluster provisioning

The cluster (`windows-gpu-test`) is provisioned from the `windows-ipv4-cluster`
branch of [shuyingbanbo/ci-infra](https://github.com/shuyingbanbo/ci-infra) via
OpenTofu (parameterized `ip_family=ipv4` + optional Windows GPU node group).

## CI

`.github/workflows/windows-gpu-smoke.yml` runs on `workflow_dispatch`:

1. Assume an AWS role via OIDC (secrets `AWS_ACCOUNT_ID`, `AWS_ROLE_NAME`).
2. `aws eks update-kubeconfig`.
3. Apply the device-plugin DaemonSet.
4. Run the CUDA smoke test Job and assert `Result = PASS`.

The EKS cluster (and its ~$400/month GPU node) must be running for the CI to pass.
