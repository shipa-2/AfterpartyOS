# Attribution and upstream sources (`aries`)

- Kernel: [`msm8974-mainline/linux`](https://github.com/msm8974-mainline/linux)
  (branch/tag pinned when the kernel package is added). Mainline Linux DTS:
  `arch/arm/boot/dts/qcom/qcom-msm8974pro-sony-xperia-shinano-aries.dts`
  (`sony,xperia-aries`).
- Reference distro packages: postmarketOS `pmaports`
  (`device-sony-leo`, `soc-qcom-msm8974`,
  `linux-postmarketos-qcom-msm8974` 6.16.12), pinned for reference only until
  adapted and verified.
- AfterpartyOS is a Kupfer fork; preserve upstream headers, SPDX tags and
  package licenses in all imported patches/recipes.
- Sony proprietary firmware (modem, ADSP, Wi-Fi, TA/DRM data) is **not**
  redistributed; extract only from the user's own device into private images.
