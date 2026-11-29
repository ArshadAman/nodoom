/**
 * Centralized motion tokens ported 1:1 from Flutter's MotionTokens
 * (`lib/core/theme/motion_tokens.dart`).
 *
 * Follows restrained cubic-bezier curves and controlled spring physics.
 */
export const motionTokens = {
  duration: {
    instant: 0.1,
    fast: 0.16,
    normal: 0.25,
    moderate: 0.35,
    slow: 0.5,
    celebration: 0.8,
  },
  ease: {
    standard: [0.2, 0.0, 0.0, 1.0] as const,
    enter: [0.0, 0.0, 0.2, 1.0] as const,
    exit: [0.4, 0.0, 1.0, 1.0] as const,
  },
  spring: {
    responsive: { type: "spring" as const, stiffness: 420, damping: 32, mass: 1 },
    soft: { type: "spring" as const, stiffness: 260, damping: 26, mass: 1 },
  },
  scale: {
    pressed: 0.97,
    subtle: 0.98,
  },
};
