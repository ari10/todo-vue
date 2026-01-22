<template>
  <li :class="{ done: todo.done }">
    <label>
      <input
        type="checkbox"
        :checked="todo.done"
        @change="toggle"
      />
      <span>{{ index + 1 }}. {{ todo.text }}</span>
    </label>

    <button @click="hapus">❌ HAPUS</button>
  </li>
</template>

<script setup>
const props = defineProps({
  todo: Object,
  index: Number
})

const emit = defineEmits(['remove', 'toggle'])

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
</style>
