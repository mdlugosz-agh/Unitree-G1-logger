# Unitree G1 – ROS 2 Jazzy

## Budowa

Z katalogu repozytorium uruchom:

```bash
./docker/build.sh
```

Skrypt buduje obraz `unitree-g1-ros2:jazzy` i kompiluje w nim:

- `livox_ros_driver2` z gałęzi `master`,
- `Livox-SDK2` z gałęzi `master` (wymagana biblioteka bazowa dla sterownika Livox),
- `realsense-ros` z gałęzi `ros2-master`,
- `librealsense2` oraz zależności ROS 2 Jazzy.

## Uruchomienie

```bash
./docker/run.sh
```

Dodatkowe argumenty są przekazywane do kontenera, np.:

```bash
./docker/run.sh ros2 launch realsense2_camera rs_launch.py
```

Kontener działa z `--privileged`, `--network host`, `--ipc host` i `--pid host`, a także ma zamontowane `/dev`, USB/udev oraz katalog repozytorium jako `/workspace/unitree`. Dzięki temu widzi urządzenia peryferyjne i może korzystać z DDS przez sieć hosta.

Jeśli używasz GUI z kontenera, na hoście wykonaj przed uruchomieniem:

```bash
xhost +local:docker
```

Skrypt automatycznie przekazuje do kontenera plik wskazany przez `XAUTHORITY` albo `~/.Xauthority`. Jeśli używasz sesji, która nie ma tego pliku, wykonaj `xhost +local:docker` przed `./docker/run.sh`.

Po zakończeniu pracy można cofnąć tę regułę:

```bash
xhost -local:docker
```

`ROS_DOMAIN_ID` można zmienić bez edycji skryptu:

```bash
ROS_DOMAIN_ID=10 ./docker/run.sh
```

## Uwagi

`--privileged` daje kontenerowi szeroki dostęp do hosta. Jest to zamierzone dla środowiska pomiarowego, ale obraz powinien być uruchamiany tylko z zaufanego źródła. Reguły udev dla RealSense/Livox są obsługiwane przez dostęp do `/dev` i `/run/udev`; jeśli dystrybucja hosta wymaga dodatkowych reguł, należy zainstalować je na hoście.

W katalogu `librealsense` znajdują się dwa podktalogu z repozytorium [https://github.com/realsenseai/librealsense](https://github.com/realsenseai/librealsense) który zadaniem jest ustawienie reguł udev.