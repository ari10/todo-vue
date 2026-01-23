<template>
  <li :class="{ done: todo.done }">
    <div class="content">
      <label>
        <input type="checkbox" :checked="todo.done" @change="toggle" />
        <span>{{ index + 1 }}. {{ todo.text }}</span>
      </label>

      <small v-if="todo.deadline">
        ⏳ {{ remainingTime }}
      </small>

      <div v-if="todo.deadline" class="progress">
        <div
          class="bar"
          :style="{ width: progress + '%', background: barColor }"
        ></div>
      </div>
    </div>

    <button @click="hapus">❌</button>
  </li>
</template>


<script setup>
import { computed, ref, onMounted, onUnmounted } from 'vue'

const props = defineProps({
  todo: Object,
  index: Number
})

const emit = defineEmits(['remove', 'toggle'])

const now = ref(Date.now())
const timer = setInterval(() => {
  if (!props.todo.done) {
    now.value = Date.now()
  }
}, 1000)


onUnmounted(() => clearInterval(timer))

const totalDuration = computed(() => {
  if (!props.todo.deadline) return 0
  return (
    new Date(props.todo.deadline).getTime() - props.todo.createdAt
  )
})

const remaining = computed(() => {
  if (props.todo.done) return 0
  if (!props.todo.deadline) return 0
  return new Date(props.todo.deadline).getTime() - now.value
})


const progress = computed(() => {
  if (props.todo.done) return 100
  if (totalDuration.value <= 0) return 0

  const value = (remaining.value / totalDuration.value) * 100
  return Math.max(0, Math.min(100, value))
})


const remainingTime = computed(() => {
  if (props.todo.done) return '✅ Selesai'
  if (!props.todo.deadline) return '⏳ Tidak ada deadline'
  if (remaining.value <= 0) return '⛔ Terlambat'

  const m = Math.floor(remaining.value / 60000)
  const s = Math.floor((remaining.value % 60000) / 1000)
  return `${m}m ${s}s`
})


const barColor = computed(() => {
  if (props.todo.done) return '#22c55e'
  if (progress.value < 30) return '#dc2626'
  if (progress.value < 60) return '#f59e0b'
  return '#22c55e'
})


function hapus() {
  emit('remove')
}
function toggle() {
  emit('toggle')
}
</script>


<style scoped>
li {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
  gap: 8px;
}

label {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}

input[type="checkbox"] {
  accent-color: #4f46e5;
}

.done {
  text-decoration: line-through;
  opacity: 0.5;
}

button {
  background: #dc2626;
  border: none;
  color: white;
  padding: 6px 10px;
  border-radius: 6px;
  cursor: pointer;
}

button:hover {
  background: #b91c1c;
}
span {
  word-break: break-word;
}

button {
  flex-shrink: 0;
}
.overdue {
  border-left: 4px solid #dc2626;
  padding-left: 8px;
}
small {
  font-size: 12px;
  opacity: 0.8;
}

.overdue {
  border-left: 4px solid #dc2626;
  padding-left: 8px;
}
.progress {
  width: 100%;
  height: 6px;
  background: #444;
  border-radius: 4px;
  margin-top: 6px;
}

.bar {
  height: 100%;
  border-radius: 4px;
  transition: width 0.5s linear;
}

</style>
