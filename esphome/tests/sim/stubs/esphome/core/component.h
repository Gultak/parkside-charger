#pragma once
// Minimal stand-ins for the ESPHome API used by parkside_charger (host simulation only)
#include <cstdint>
#include <functional>
#include <string>
#include <vector>
namespace esphome {
namespace setup_priority { static const float DATA = 600.0f; }
// set_interval(): the simulation calls every registered callback once per time step
inline std::vector<std::function<void()>> &sim_intervals() {
  static std::vector<std::function<void()>> v;
  return v;
}
class Component {
 public:
  virtual ~Component() = default;
  void set_interval(const std::string &, uint32_t, std::function<void()> f) { sim_intervals().push_back(f); }
  virtual void setup() {}
  virtual void dump_config() {}
  virtual float get_setup_priority() const { return 0; }
};
class PollingComponent : public Component {
 public:
  virtual void update() = 0;
};
}  // namespace esphome
